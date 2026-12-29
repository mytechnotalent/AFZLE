# Week 68a: Every Line and Every Step in GDB

This is the second notebook of [Week 68](WEEK068.md), *Time, Keys and Movement: The Same Speed on Every Computer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `order.asm`: the source code

```nasm
;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Order", 0                                          ; title of the window
Left:
  dd        100.0                                               ; column of the box
Speed:
  dd        200.0                                               ; pixels per second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a box to the right.
;
; @details The way is the speed times the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  call      GetFrameTime wrt ..plt                              ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  movss     [Left], xmm0                                        ; keep the place
  cvttss2si edi, [Left]                                         ; column in whole pixels
  mov       esi, 180                                            ; row
  mov       edx, 40                                             ; width
  mov       ecx, 40                                             ; height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw it
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern GetFrameTime`                                     | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Order", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Left:`                                                   | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 39       | `dd 100.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `Speed:`                                                  | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 41       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `main:`                                                   | The function `main` begins here. What it does: Moves a box to the right. |
| 58       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 59       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 61       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 62       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 64       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 65       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 69       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 70       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 72       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `call GetFrameTime wrt ..plt`                             | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `mulss xmm0, [Speed]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 75       | `addss xmm0, [Left]`                                      | It adds the number in memory at the place that is called `Left` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 76       | `movss [Left], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Left`. No flag changes. |
| 77       | `cvttss2si edi, [Left]`                                   | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Left` and puts the result into `edi`. No flag changes. |
| 78       | `mov esi, 180`                                            | It puts the number 180 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 79       | `mov edx, 40`                                             | It puts the number 40 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 80       | `mov ecx, 40`                                             | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 81       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 82       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 83       | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 84       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 85       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 86       | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 87       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 88       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 89       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 90       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 96       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK068
$ nasm -f elf64 order.asm
$ gcc order.o -o order -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./order
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e460 in main ()
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 68 order
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 47, line 59: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe998     140737488349592        r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x7fffffffe988     140737488349576        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e464     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `rsp` held `0x7fffffffe858`. The processor calculates 0x7fffffffe858 − 8 = 0x7fffffffe850 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe850`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 47, line 60: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e464 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe998     140737488349592        r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x7fffffffe988     140737488349576        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e469     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e464` and is now `0x55555555e469`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 47, line 61: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e469 <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe998     140737488349592        r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e46e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe988` (with a sign that is -5752). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe988` and is now `0x190`. `rip` was `0x55555555e469` and is now `0x55555555e46e`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 47, line 62: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e46e <main+14>:    lea    rdx,[rip+0xe7b9b]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e475     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe998` and is now `0x555555646010`. `rip` was `0x55555555e46e` and is now `0x55555555e475`. The instruction is 7 bytes long (`48 8d 15 9b 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 47, line 63: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e475 <main+21>:    call   0x55555555e4f0 <InitWindow>
(gdb) nexti
[New LWP 95780]
[New LWP 95781]
[New LWP 95782]
[New LWP 95783]
[New LWP 95784]
[New LWP 95785]
[New LWP 95786]
[New LWP 95787]
[New LWP 95788]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e47a     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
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

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x55555555e475` and is now `0x55555555e47a`. The instruction is 5 bytes long (`e8 76 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 47, line 64: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47a <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e47f     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47a` and is now `0x55555555e47f`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 47, line 65: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e47f <main+31>:    call   0x55555555e61a <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e484
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e47f` and is now `0x55555555e484`. The instruction is 5 bytes long (`e8 96 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 47, line 67: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e557 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x297              [ CF PF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ce 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 47, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 47, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4e2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e48d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e48d`. The instruction is 2 bytes long (`75 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 47, line 70: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e48d <main.main_Next+9>:    call   0x555555577a40 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe750     140737488349008        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e492     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514d8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe750`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x202` and is now `0x0`. `rip` was `0x55555555e48d` and is now `0x55555555e492`. The instruction is 5 bytes long (`e8 ae 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 47, line 71: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e492 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e497     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe750` (with a sign that is -6320). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe750` and is now `0xff0e0c08`. `rip` was `0x55555555e492` and is now `0x55555555e497`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 47, line 72: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e497 <main.main_Next+19>:    call   0x5555555779d0 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e49c     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6e0, 0x7ffff4dbe82f}, v16_int8 = {0xe0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6e0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6e0}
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
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe680`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e497` and is now `0x55555555e49c`. The instruction is 5 bytes long (`e8 34 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 47, line 73: `call GetFrameTime wrt ..plt`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e49c <main.main_Next+24>:    call   0x55555555e600 <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4a1     <main.main_Next+29>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e49c` and is now `0x55555555e4a1`. The instruction is 5 bytes long (`e8 5f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 47, line 74: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x55555555e4a1 <main.main_Next+29>:    mulss  xmm0,DWORD PTR [rip+0xe7b71]        # 0x55555564601a
(gdb) x/4xb 0x55555564601a
0x55555564601a:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4a9     <main.main_Next+37>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555564601a
0x55555564601a:    0x00    0x00    0x48    0x43
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564601a`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 200 = 3.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a1` and is now `0x55555555e4a9`. The instruction is 8 bytes long (`f3 0f 59 05 71 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564601a` (`Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 16 of 47, line 75: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x55555555e4a9 <main.main_Next+37>:    addss  xmm0,DWORD PTR [rip+0xe7b65]        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4b1     <main.main_Next+45>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0x00    0x00    0xc8    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x555555646018:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_double = {0x42ceaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xce, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42ceaaab, 0x0}, uint128 = 0x42ceaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It calculates with the lowest float of each register: 3.333333 + 100 = 103.3333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a9` and is now `0x55555555e4b1`. The instruction is 8 bytes long (`f3 0f 58 05 65 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646016` (`Left`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 17 of 47, line 76: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555e4b1 <main.main_Next+45>:    movss  DWORD PTR [rip+0xe7b5d],xmm0        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4b9     <main.main_Next+53>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_double = {0x42ceaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xce, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42ceaaab, 0x0}, uint128 = 0x42ceaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 103.3333.
- **Registers:**  `rip` was `0x55555555e4b1` and is now `0x55555555e4b9`. The instruction is 8 bytes long (`f3 0f 11 05 5d 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555646016` (`Left`) were `00 00 c8 42` and are now `ab aa ce 42`. The lowest byte stands first. As a float that is 103.3333.

#### Step 18 of 47, line 77: `cvttss2si edi, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4b9 <main.main_Next+53>:    cvttss2si edi,DWORD PTR [rip+0xe7b55]        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x67               103                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4c1     <main.main_Next+61>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It makes a whole number from the float 103.3333. Everything behind the point is cut off, and `edi` becomes 103.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x67`. `rip` was `0x55555555e4b9` and is now `0x55555555e4c1`. The instruction is 8 bytes long (`f3 0f 2c 3d 55 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646016` (`Left`): `ab aa ce 42`. The lowest byte stands first. Reading does not change them. As a float that is 103.3333.

#### Step 19 of 47, line 78: `mov esi, 180`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e4c1 <main.main_Next+61>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x67               103                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4c6     <main.main_Next+66>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb4`. `rip` was `0x55555555e4c1` and is now `0x55555555e4c6`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 47, line 79: `mov edx, 40`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4c6 <main.main_Next+66>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x67               103                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4cb     <main.main_Next+71>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x55555555e4c6` and is now `0x55555555e4cb`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 47, line 80: `mov ecx, 40`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Next+71>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x67               103                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4d0     <main.main_Next+76>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x28`. `rip` was `0x55555555e4cb` and is now `0x55555555e4d0`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 47, line 81: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4d0 <main.main_Next+76>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x67               103                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4d6     <main.main_Next+82>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e4d0` and is now `0x55555555e4d6`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 47, line 82: `call DrawRectangle wrt ..plt`

*draw it*

```text
(gdb) x/i $rip
=> 0x55555555e4d6 <main.main_Next+82>:    call   0x5555555a0330 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e450     93825034413136         r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x555557d8e450     93825034413136         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4db     <main.main_Next+87>   gs_base 0x0                0
* r8  0x555557defd10     93825034812688       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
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
xmm8           {v8_bfloat16 = {0x0, 0x42ce, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42ce, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ce0000, 0x43340000, 0x0, 0x0}, v2_double = {0x4334000042ce0000, 0x0}, v16_int8 = {0x0, 0x0, 0xce, 0x42, 0x0, 0x0, 0x34, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42ce, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ce0000, 0x43340000, 0x0, 0x0}, v2_int64 = {0x4334000042ce0000, 0x0}, uint128 = 0x4334000042ce0000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v8_half = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_float = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_double = {0x42200000435c0000, 0x4220000042200000}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42}, v8_int16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_int32 = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_int64 = {0x42200000435c0000, 0x4220000042200000}, uint128 = 0x422000004220000042200000435c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x28` and is now `0x0`. `rdx` was `0x28` and is now `0x555557d8e450`. `rsi` was `0xb4` and is now `0x555557d8e450`. `rdi` was `0x67` and is now `0x555555651488`. `r8` was `0xff88ff39` and is now `0x555557defd10`. `rip` was `0x55555555e4d6` and is now `0x55555555e4db`. The instruction is 5 bytes long (`e8 55 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 47, line 83: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e4db <main.main_Next+87>:    call   0x55555555e56b <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x17621            95777                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4e0     <main.main_Next+92>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x27eb, 0xd07d, 0xdd9c, 0x3fd5, 0x7714, 0x2da5, 0xfffa, 0x3fe0}, v8_half = {0x27eb, 0xd07d, 0xdd9c, 0x3fd5, 0x7714, 0x2da5, 0xfffa, 0x3fe0}, v4_float = {0xd07d27eb, 0x3fd5dd9c, 0x2da57714, 0x3fe0fffa}, v2_double = {0x3fd5dd9cd07d27eb, 0x3fe0fffa2da57714}, v16_int8 = {0xeb, 0x27, 0x7d, 0xd0, 0x9c, 0xdd, 0xd5, 0x3f, 0x14, 0x77, 0xa5, 0x2d, 0xfa, 0xff, 0xe0, 0x3f}, v8_int16 = {0x27eb, 0xd07d, 0xdd9c, 0x3fd5, 0x7714, 0x2da5, 0xfffa, 0x3fe0}, v4_int32 = {0xd07d27eb, 0x3fd5dd9c, 0x2da57714, 0x3fe0fffa}, v2_int64 = {0x3fd5dd9cd07d27eb, 0x3fe0fffa2da57714}, uint128 = 0x3fe0fffa2da577143fd5dd9cd07d27eb}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x7714, 0x2da5, 0xfffa, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7714, 0x2da5, 0xfffa, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2da57714, 0x3fe0fffa, 0x0, 0x0}, v2_double = {0x3fe0fffa2da57714, 0x0}, v16_int8 = {0x14, 0x77, 0xa5, 0x2d, 0xfa, 0xff, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7714, 0x2da5, 0xfffa, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2da57714, 0x3fe0fffa, 0x0, 0x0}, v2_int64 = {0x3fe0fffa2da57714, 0x0}, uint128 = 0x3fe0fffa2da57714}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v8_half = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_float = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_double = {0xffffffffe3f40000, 0x28000000000000}, v16_int8 = {0x0, 0x0, 0xf4, 0xe3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x28, 0x0}, v8_int16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_int32 = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_int64 = {0xffffffffe3f40000, 0x28000000000000}, uint128 = 0x28000000000000ffffffffe3f40000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0xc08, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v8_half = {0x1, 0xc08, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_float = {0xc080001, 0x0, 0xffd80000, 0xffd80000}, v2_double = {0xc080001, 0xffd80000ffd80000}, v16_int8 = {0x1, 0x0, 0x8, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd8, 0xff, 0x0, 0x0, 0xd8, 0xff}, v8_int16 = {0x1, 0xc08, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_int32 = {0xc080001, 0x0, 0xffd80000, 0xffd80000}, v2_int64 = {0xc080001, 0xffd80000ffd80000}, uint128 = 0xffd80000ffd80000000000000c080001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xeffc, 0x667f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xeffc, 0x667f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xeffc0000, 0x667f, 0x0, 0x0}, v2_double = {0x667feffc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xfc, 0xef, 0x7f, 0x66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xeffc, 0x667f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xeffc0000, 0x667f, 0x0, 0x0}, v2_int64 = {0x667feffc0000, 0x0}, uint128 = 0x667feffc0000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffd80000, 0x0, 0x0, 0x0}, v2_double = {0xffd80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffd80000, 0x0, 0x0, 0x0}, v2_int64 = {0xffd80000, 0x0}, uint128 = 0xffd80000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x1644, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1644, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x16440000, 0x0, 0x0, 0x0}, v2_double = {0x16440000, 0x0}, v16_int8 = {0x0, 0x0, 0x44, 0x16, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x1644, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x16440000, 0x0, 0x0, 0x0}, v2_int64 = {0x16440000, 0x0}, uint128 = 0x16440000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x6680, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6680, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x6680, 0x0, 0x0}, v2_double = {0x668000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6680, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x6680, 0x0, 0x0}, v2_int64 = {0x668000000000, 0x0}, uint128 = 0x668000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17621`. `rdx` was `0x555557d8e450` and is now `0x1`. `rsi` was `0x555557d8e450` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defd10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe680` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e4db` and is now `0x55555555e4e0`. The instruction is 5 bytes long (`e8 8b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 47, line 84: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e4e0 <main.main_Next+92>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x17621            95777                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e4e0` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 47, line 67: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e557 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x17621            95777                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ce 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 47, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17621            95777                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 47, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4e2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17621            95777                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e48d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e48d`. The instruction is 2 bytes long (`75 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 47, line 70: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e48d <main.main_Next+9>:    call   0x555555577a40 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe750     140737488349008        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e492     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x17621` and is now `0x0`. `rdx` was `0x1` and is now `0x5555556514d8`. `rdi` was `0x555555724de0` and is now `0x7fffffffe750`. `r10` was `0x2` and is now `0x0`. `r11` was `0x7ffff7d00740` and is now `0x0`. `rip` was `0x55555555e48d` and is now `0x55555555e492`. The instruction is 5 bytes long (`e8 ae 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 47, line 71: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e492 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e497     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe750` (with a sign that is -6320). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe750` and is now `0xff0e0c08`. `rip` was `0x55555555e492` and is now `0x55555555e497`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 47, line 72: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e497 <main.main_Next+19>:    call   0x5555555779d0 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e49c     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6e0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe6e0, 0x7ffff4dbeb48}, v16_int8 = {0xe0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6e0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe6e0, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe6e0}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe680`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e497` and is now `0x55555555e49c`. The instruction is 5 bytes long (`e8 34 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 47, line 73: `call GetFrameTime wrt ..plt`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e49c <main.main_Next+24>:    call   0x55555555e600 <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4a1     <main.main_Next+29>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e49c` and is now `0x55555555e4a1`. The instruction is 5 bytes long (`e8 5f 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 47, line 74: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x55555555e4a1 <main.main_Next+29>:    mulss  xmm0,DWORD PTR [rip+0xe7b71]        # 0x55555564601a
(gdb) x/4xb 0x55555564601a
0x55555564601a:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4a9     <main.main_Next+37>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555564601a
0x55555564601a:    0x00    0x00    0x48    0x43
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564601a`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 200 = 3.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a1` and is now `0x55555555e4a9`. The instruction is 8 bytes long (`f3 0f 59 05 71 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564601a` (`Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 34 of 47, line 75: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x55555555e4a9 <main.main_Next+37>:    addss  xmm0,DWORD PTR [rip+0xe7b65]        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4b1     <main.main_Next+45>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x555555646018:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d55556, 0x0, 0x0, 0x0}, v2_double = {0x42d55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d55556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d55556, 0x0}, uint128 = 0x42d55556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It calculates with the lowest float of each register: 3.333333 + 103.3333 = 106.6667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a9` and is now `0x55555555e4b1`. The instruction is 8 bytes long (`f3 0f 58 05 65 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646016` (`Left`): `ab aa ce 42`. The lowest byte stands first. Reading does not change them. As a float that is 103.3333.

#### Step 35 of 47, line 76: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555e4b1 <main.main_Next+45>:    movss  DWORD PTR [rip+0xe7b5d],xmm0        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4b9     <main.main_Next+53>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0x56    0x55    0xd5    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d55556, 0x0, 0x0, 0x0}, v2_double = {0x42d55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d55556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d55556, 0x0}, uint128 = 0x42d55556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 106.6667.
- **Registers:**  `rip` was `0x55555555e4b1` and is now `0x55555555e4b9`. The instruction is 8 bytes long (`f3 0f 11 05 5d 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555646016` (`Left`) were `ab aa ce 42` and are now `56 55 d5 42`. The lowest byte stands first. As a float that is 106.6667.

#### Step 36 of 47, line 77: `cvttss2si edi, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4b9 <main.main_Next+53>:    cvttss2si edi,DWORD PTR [rip+0xe7b55]        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0x56    0x55    0xd5    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x6a               106                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4c1     <main.main_Next+61>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0x56    0x55    0xd5    0x42
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Left`. It makes a whole number from the float 106.6667. Everything behind the point is cut off, and `edi` becomes 106.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x6a`. `rip` was `0x55555555e4b9` and is now `0x55555555e4c1`. The instruction is 8 bytes long (`f3 0f 2c 3d 55 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646016` (`Left`): `56 55 d5 42`. The lowest byte stands first. Reading does not change them. As a float that is 106.6667.

#### Step 37 of 47, line 78: `mov esi, 180`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e4c1 <main.main_Next+61>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x6a               106                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4c6     <main.main_Next+66>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb4`. `rip` was `0x55555555e4c1` and is now `0x55555555e4c6`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 47, line 79: `mov edx, 40`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4c6 <main.main_Next+66>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x6a               106                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4cb     <main.main_Next+71>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x55555555e4c6` and is now `0x55555555e4cb`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 47, line 80: `mov ecx, 40`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Next+71>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x6a               106                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4d0     <main.main_Next+76>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x28`. `rip` was `0x55555555e4cb` and is now `0x55555555e4d0`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 47, line 81: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4d0 <main.main_Next+76>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x6a               106                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4d6     <main.main_Next+82>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e4d0` and is now `0x55555555e4d6`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 47, line 82: `call DrawRectangle wrt ..plt`

*draw it*

```text
(gdb) x/i $rip
=> 0x55555555e4d6 <main.main_Next+82>:    call   0x5555555a0330 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e450     93825034413136         r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x555557d8e450     93825034413136         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4db     <main.main_Next+87>   gs_base 0x0                0
* r8  0x555557defd10     93825034812688       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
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
xmm8           {v8_bfloat16 = {0x0, 0x42d4, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42d4, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d40000, 0x43340000, 0x0, 0x0}, v2_double = {0x4334000042d40000, 0x0}, v16_int8 = {0x0, 0x0, 0xd4, 0x42, 0x0, 0x0, 0x34, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x42d4, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d40000, 0x43340000, 0x0, 0x0}, v2_int64 = {0x4334000042d40000, 0x0}, uint128 = 0x4334000042d40000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v8_half = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_float = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_double = {0x42200000435c0000, 0x4220000042200000}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42}, v8_int16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_int32 = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_int64 = {0x42200000435c0000, 0x4220000042200000}, uint128 = 0x422000004220000042200000435c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x28` and is now `0x0`. `rdx` was `0x28` and is now `0x555557d8e450`. `rsi` was `0xb4` and is now `0x555557d8e450`. `rdi` was `0x6a` and is now `0x555555651488`. `r8` was `0xff88ff39` and is now `0x555557defd10`. `rip` was `0x55555555e4d6` and is now `0x55555555e4db`. The instruction is 5 bytes long (`e8 55 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 47, line 83: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e4db <main.main_Next+87>:    call   0x55555555e56b <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x17621            95777                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4e0     <main.main_Next+92>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x8cba, 0x1b9d, 0x7893, 0x3fd8, 0x61b5, 0xbbc1, 0xd564, 0x3fe0}, v8_half = {0x8cba, 0x1b9d, 0x7893, 0x3fd8, 0x61b5, 0xbbc1, 0xd564, 0x3fe0}, v4_float = {0x1b9d8cba, 0x3fd87893, 0xbbc161b5, 0x3fe0d564}, v2_double = {0x3fd878931b9d8cba, 0x3fe0d564bbc161b5}, v16_int8 = {0xba, 0x8c, 0x9d, 0x1b, 0x93, 0x78, 0xd8, 0x3f, 0xb5, 0x61, 0xc1, 0xbb, 0x64, 0xd5, 0xe0, 0x3f}, v8_int16 = {0x8cba, 0x1b9d, 0x7893, 0x3fd8, 0x61b5, 0xbbc1, 0xd564, 0x3fe0}, v4_int32 = {0x1b9d8cba, 0x3fd87893, 0xbbc161b5, 0x3fe0d564}, v2_int64 = {0x3fd878931b9d8cba, 0x3fe0d564bbc161b5}, uint128 = 0x3fe0d564bbc161b53fd878931b9d8cba}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x61b5, 0xbbc1, 0xd564, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x61b5, 0xbbc1, 0xd564, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbbc161b5, 0x3fe0d564, 0x0, 0x0}, v2_double = {0x3fe0d564bbc161b5, 0x0}, v16_int8 = {0xb5, 0x61, 0xc1, 0xbb, 0x64, 0xd5, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x61b5, 0xbbc1, 0xd564, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbbc161b5, 0x3fe0d564, 0x0, 0x0}, v2_int64 = {0x3fe0d564bbc161b5, 0x0}, uint128 = 0x3fe0d564bbc161b5}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v8_half = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_float = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_double = {0xffffffffe3f40000, 0x28000000000000}, v16_int8 = {0x0, 0x0, 0xf4, 0xe3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x28, 0x0}, v8_int16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_int32 = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_int64 = {0xffffffffe3f40000, 0x28000000000000}, uint128 = 0x28000000000000ffffffffe3f40000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0xb90, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v8_half = {0x1, 0xb90, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_float = {0xb900001, 0x0, 0xffd80000, 0xffd80000}, v2_double = {0xb900001, 0xffd80000ffd80000}, v16_int8 = {0x1, 0x0, 0x90, 0xb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd8, 0xff, 0x0, 0x0, 0xd8, 0xff}, v8_int16 = {0x1, 0xb90, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_int32 = {0xb900001, 0x0, 0xffd80000, 0xffd80000}, v2_int64 = {0xb900001, 0xffd80000ffd80000}, uint128 = 0xffd80000ffd80000000000000b900001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xef84, 0x697f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xef84, 0x697f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef840000, 0x697f, 0x0, 0x0}, v2_double = {0x697fef840000, 0x0}, v16_int8 = {0x0, 0x0, 0x84, 0xef, 0x7f, 0x69, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xef84, 0x697f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef840000, 0x697f, 0x0, 0x0}, v2_int64 = {0x697fef840000, 0x0}, uint128 = 0x697fef840000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x16bc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x16bc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x16bc0000, 0x0, 0x0, 0x0}, v2_double = {0x16bc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbc, 0x16, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x16bc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x16bc0000, 0x0, 0x0, 0x0}, v2_int64 = {0x16bc0000, 0x0}, uint128 = 0x16bc0000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x6980, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x6980, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x6980, 0x0, 0x0}, v2_double = {0x698000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x69, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x6980, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x6980, 0x0, 0x0}, v2_int64 = {0x698000000000, 0x0}, uint128 = 0x698000000000}
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17621`. `rdx` was `0x555557d8e450` and is now `0x1`. `rsi` was `0x555557d8e450` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defd10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe680` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e4db` and is now `0x55555555e4e0`. The instruction is 5 bytes long (`e8 8b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 47, line 84: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e4e0 <main.main_Next+92>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x17621            95777                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x555555646018:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e4e0` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+43
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+130
(gdb) continue
```

#### Step 44 of 47, line 86: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e4e2 <main.main_Close>:    call   0x55555557f910 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555e4e7
(gdb) continue
[LWP 95787 exited]
[LWP 95786 exited]
[LWP 95785 exited]
[LWP 95784 exited]
[LWP 95780 exited]
[LWP 95781 exited]
[LWP 95782 exited]
[LWP 95783 exited]
[LWP 95788 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674040     93824993411136         r12 0x7fffffffe988     140737488349576        es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4e7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x555555646018:    0x95    0x43    0x00    0x00    0x48    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe63c, 0x0}, v16_int8 = {0x3c, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe63c, 0x0}, uint128 = 0x7fffffffe63c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v8_half = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v4_float = {0x556c0990, 0x5555, 0x556c0e80, 0x5555}, v2_double = {0x5555556c0990, 0x5555556c0e80}, v16_int8 = {0x90, 0x9, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0xe, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556c0990, 0x5555, 0x556c0e80, 0x5555}, v2_int64 = {0x5555556c0990, 0x5555556c0e80}, uint128 = 0x5555556c0e8000005555556c0990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x5555556c1370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x13, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x5555556c1370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c000005555556c1370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v8_half = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_float = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_double = {0x5555556bbe60, 0x5555556c2110}, v16_int8 = {0x60, 0xbe, 0x6b, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x21, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_int64 = {0x5555556bbe60, 0x5555556c2110}, uint128 = 0x5555556c211000005555556bbe60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v8_half = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v4_float = {0x556c2660, 0x5555, 0x556c2cc0, 0x5555}, v2_double = {0x5555556c2660, 0x5555556c2cc0}, v16_int8 = {0x60, 0x26, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x2c, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556c2660, 0x5555, 0x556c2cc0, 0x5555}, v2_int64 = {0x5555556c2660, 0x5555556c2cc0}, uint128 = 0x5555556c2cc000005555556c2660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v8_half = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_float = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_double = {0x5555556bbe60, 0x5555556c2110}, v16_int8 = {0x60, 0xbe, 0x6b, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x21, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_int64 = {0x5555556bbe60, 0x5555556c2110}, uint128 = 0x5555556c211000005555556bbe60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x5555556c1370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x13, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x5555556c1370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c000005555556c1370}
```

- **What:** It calls a function that we did not write: `CloseWindow wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x17621` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674040`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x3d` and is now `0x0`. `rip` was `0x55555555e4e2` and is now `0x55555555e4e7`. The instruction is 5 bytes long (`e8 29 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 47, line 88: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e4e7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x55555555e4e9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x555555646018:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e4e7` and is now `0x55555555e4e9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 47, line 89: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e4e9 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe858     0x7fffffffe858       * rip    0x55555555e4ed     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe858:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe868:    0x00007fffffffe988    0x00000001ffffe998
0x7fffffffe878:    0x000055555555e460    0x00007fffffffe8b0
0x7fffffffe888:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x555555646018:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** `rsp` held `0x7fffffffe850`. The processor calculates 0x7fffffffe850 + 8 = 0x7fffffffe858 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe850` and is now `0x7fffffffe858`. `rip` was `0x55555555e4e9` and is now `0x55555555e4ed`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 47 of 47, line 90: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555e4ed <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe988     140737488349576        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe900     0x7fffffffe900         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe988
0x7fffffffe870:    0x00000001ffffe998    0x000055555555e460
0x7fffffffe880:    0x00007fffffffe8b0    0x00007ffff7ab3eff
0x7fffffffe890:    0x0000000000000000    0xf2d33a1b866b16a1
(gdb) x/14xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x555555646018:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe858` and is now `0x7fffffffe860`. `rip` was `0x55555555e4ed` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe858`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `ball.asm`: the source code

```nasm
;
; FILE: ball.asm
;
; DESCRIPTION:
; A ball flies through the window and bounces.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Ball", 0                                           ; title of the window
Left:
  dd        40.0                                                ; column of the ball
Speed:
  dd        300.0                                               ; pixels per second
Edge:
  dd        600.0                                               ; last column that is allowed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a ball with the same speed on every computer.
;
; @details The way is the speed times the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  call      GetFrameTime wrt ..plt                              ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the left edge is 0
  ucomiss   xmm0, xmm1                                          ; is the ball too far left?
  jb        .main_Bounce                                        ; yes, turn around
  ucomiss   xmm0, [Edge]                                        ; is it too far right?
  jbe       .main_Keep                                          ; no, all is well
.main_Bounce:
  maxss     xmm0, xmm1                                          ; not farther than the left edge
  minss     xmm0, [Edge]                                        ; not farther than the right edge
  subss     xmm1, [Speed]                                       ; 0 minus the speed
  movss     [Speed], xmm1                                       ; turns it around
.main_Keep:
  movss     [Left], xmm0                                        ; keep the place
  cvttss2si edi, [Left]                                         ; column in whole pixels
  mov       esi, 180                                            ; row
  mov       edx, 40                                             ; width
  mov       ecx, 40                                             ; height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the ball
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern GetFrameTime`                                     | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Ball", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Left:`                                                   | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 39       | `dd 40.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `Speed:`                                                  | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 41       | `dd 300.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `Edge:`                                                   | A name for the memory that follows. In the code, `Edge` is the address of its first byte, and `[Edge]` is what lies there. |
| 43       | `dd 600.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Moves a ball with the same speed on every computer. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 63       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 64       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 67       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 69       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 71       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 72       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 74       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `call GetFrameTime wrt ..plt`                             | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `mulss xmm0, [Speed]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 77       | `addss xmm0, [Left]`                                      | It adds the number in memory at the place that is called `Left` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 78       | `xorps xmm1, xmm1`                                        | It compares `xmm1` with itself, bit by bit. Equal bits give 0, so all of `xmm1` becomes 0. That is 0.0 as a float. No flag changes. |
| 79       | `ucomiss xmm0, xmm1`                                      | It compares the float in `xmm0` with the number in `xmm1`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 80       | `jb .main_Bounce`                                         | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Bounce`. If no, it simply goes on with the next line. |
| 81       | `ucomiss xmm0, [Edge]`                                    | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 82       | `jbe .main_Keep`                                          | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Keep`. If no, it simply goes on with the next line. |
| 83       | `.main_Bounce:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Bounce`. |
| 84       | `maxss xmm0, xmm1`                                        | It compares the float in `xmm0` with the number in `xmm1`, and keeps the larger one in `xmm0`. There is no jump. No flag changes. |
| 85       | `minss xmm0, [Edge]`                                      | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 86       | `subss xmm1, [Speed]`                                     | It subtracts the number in memory at the place that is called `Speed` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 87       | `movss [Speed], xmm1`                                     | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Speed`. No flag changes. |
| 88       | `.main_Keep:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Keep`. |
| 89       | `movss [Left], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Left`. No flag changes. |
| 90       | `cvttss2si edi, [Left]`                                   | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Left` and puts the result into `edi`. No flag changes. |
| 91       | `mov esi, 180`                                            | It puts the number 180 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 92       | `mov edx, 40`                                             | It puts the number 40 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 93       | `mov ecx, 40`                                             | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 94       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 95       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 96       | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 97       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 100      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 109      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `ball` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK068
$ nasm -f elf64 ball.asm
$ gcc ball.o -o ball -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./ball
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e460 in main ()
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 68 ball
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e464     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** `rsp` held `0x7fffffffe838`. The processor calculates 0x7fffffffe838 − 8 = 0x7fffffffe830 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 61, line 62: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e464 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e469     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e464` and is now `0x55555555e469`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 61, line 63: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e469 <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e46e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe968` (with a sign that is -5784). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe968` and is now `0x190`. `rip` was `0x55555555e469` and is now `0x55555555e46e`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 61, line 64: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e46e <main+14>:    lea    rdx,[rip+0xe7b9b]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e475     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe978` and is now `0x555555646010`. `rip` was `0x55555555e46e` and is now `0x55555555e475`. The instruction is 7 bytes long (`48 8d 15 9b 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e475 <main+21>:    call   0x55555555e530 <InitWindow>
(gdb) nexti
[New LWP 95527]
[New LWP 95528]
[New LWP 95529]
[New LWP 95531]
[New LWP 95532]
[New LWP 95533]
[New LWP 95534]
[New LWP 95535]
[New LWP 95536]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e47a     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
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

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x55555555e475` and is now `0x55555555e47a`. The instruction is 5 bytes long (`e8 b6 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 61, line 66: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47a <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e47f     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47a` and is now `0x55555555e47f`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 67: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e47f <main+31>:    call   0x55555555e65a <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e484
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e47f` and is now `0x55555555e484`. The instruction is 5 bytes long (`e8 d6 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 69: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e597 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x293              [ CF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 0e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 61, line 70: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 61, line 71: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e516 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e491     <main.main_Next+13>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e491`. The instruction is 6 bytes long (`0f 85 85 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 61, line 72: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e491 <main.main_Next+13>:    call   0x555555577a80 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e496     <main.main_Next+18>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514d8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe730`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x202` and is now `0x0`. `rip` was `0x55555555e491` and is now `0x55555555e496`. The instruction is 5 bytes long (`e8 ea 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 61, line 73: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e496 <main.main_Next+18>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e49b     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe730` (with a sign that is -6352). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0xff0e0c08`. `rip` was `0x55555555e496` and is now `0x55555555e49b`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 61, line 74: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e49b <main.main_Next+23>:    call   0x555555577a10 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a0     <main.main_Next+28>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6c0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6c0, 0x7ffff4dbe82f}, v16_int8 = {0xc0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6c0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6c0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6c0}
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
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e49b` and is now `0x55555555e4a0`. The instruction is 5 bytes long (`e8 70 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 61, line 75: `call GetFrameTime wrt ..plt`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e4a0 <main.main_Next+28>:    call   0x55555555e640 <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a5     <main.main_Next+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e4a0` and is now `0x55555555e4a5`. The instruction is 5 bytes long (`e8 9b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 61, line 76: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x55555555e4a5 <main.main_Next+33>:    mulss  xmm0,DWORD PTR [rip+0xe7b6c]        # 0x555555646019
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ad     <main.main_Next+41>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00001, 0x0, 0x0, 0x0}, v2_double = {0x40a00001, 0x0}, v16_int8 = {0x1, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00001, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00001, 0x0}, uint128 = 0x40a00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646019`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 300 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a5` and is now `0x55555555e4ad`. The instruction is 8 bytes long (`f3 0f 59 05 6c 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646019` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 16 of 61, line 77: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Next+41>:    addss  xmm0,DWORD PTR [rip+0xe7b60]        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b5     <main.main_Next+49>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x20    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It calculates with the lowest float of each register: 5 + 40 = 45. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4ad` and is now `0x55555555e4b5`. The instruction is 8 bytes long (`f3 0f 58 05 60 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646015` (`Left`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 17 of 61, line 78: `xorps xmm1, xmm1`

*the left edge is 0*

```text
(gdb) x/i $rip
=> 0x55555555e4b5 <main.main_Next+49>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b8     <main.main_Next+52>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x55555555e4b5` and is now `0x55555555e4b8`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 79: `ucomiss xmm0, xmm1`

*is the ball too far left?*

```text
(gdb) x/i $rip
=> 0x55555555e4b8 <main.main_Next+52>:    ucomiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bb     <main.main_Next+55>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: 45 and 0. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x55555555e4b8` and is now `0x55555555e4bb`. The instruction is 3 bytes long (`0f 2e c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 80: `jb .main_Bounce`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Next+55>:    jb     0x55555555e4c6 <main.main_Bounce>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bd     <main.main_Next+57>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e4bb` and is now `0x55555555e4bd`. The instruction is 2 bytes long (`72 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 81: `ucomiss xmm0, [Edge]`

*is it too far right?*

```text
(gdb) x/i $rip
=> 0x55555555e4bd <main.main_Next+57>:    ucomiss xmm0,DWORD PTR [rip+0xe7b59]        # 0x55555564601d
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c4     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564601d`. That is the place that we call `Edge`. It compares two floats: 45 and 600. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x55555555e4bd` and is now `0x55555555e4c4`. The instruction is 7 bytes long (`0f 2e 05 59 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564601d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 21 of 61, line 82: `jbe .main_Keep`

*no, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e4c4 <main.main_Next+64>:    jbe    0x55555555e4e2 <main.main_Keep>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e2     <main.main_Keep>    gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Keep`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e4c4` and is now `0x55555555e4e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 89: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555e4e2 <main.main_Keep>:    movss  DWORD PTR [rip+0xe7b2b],xmm0        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ea     <main.main_Keep+8>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 45.
- **Registers:**  `rip` was `0x55555555e4e2` and is now `0x55555555e4ea`. The instruction is 8 bytes long (`f3 0f 11 05 2b 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555646015` (`Left`) were `00 00 20 42` and are now `00 00 34 42`. The lowest byte stands first. As a float that is 45.

#### Step 23 of 61, line 90: `cvttss2si edi, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4ea <main.main_Keep+8>:    cvttss2si edi,DWORD PTR [rip+0xe7b23]        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x2d               45                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4f2     <main.main_Keep+16>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It makes a whole number from the float 45. Everything behind the point is cut off, and `edi` becomes 45.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x2d`. `rip` was `0x55555555e4ea` and is now `0x55555555e4f2`. The instruction is 8 bytes long (`f3 0f 2c 3d 23 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646015` (`Left`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 24 of 61, line 91: `mov esi, 180`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e4f2 <main.main_Keep+16>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x2d               45                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4f7     <main.main_Keep+21>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb4`. `rip` was `0x55555555e4f2` and is now `0x55555555e4f7`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 92: `mov edx, 40`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4f7 <main.main_Keep+21>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x2d               45                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4fc     <main.main_Keep+26>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x55555555e4f7` and is now `0x55555555e4fc`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 93: `mov ecx, 40`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4fc <main.main_Keep+26>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x2d               45                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e501     <main.main_Keep+31>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x28`. `rip` was `0x55555555e4fc` and is now `0x55555555e501`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 94: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e501 <main.main_Keep+31>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x2d               45                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e507     <main.main_Keep+37>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e501` and is now `0x55555555e507`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 61, line 95: `call DrawRectangle wrt ..plt`

*draw the ball*

```text
(gdb) x/i $rip
=> 0x55555555e507 <main.main_Keep+37>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e300     93825034412800         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x555557d8e300     93825034412800         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e50c     <main.main_Keep+42>   gs_base 0x0                0
* r8  0x555557defbe0     93825034812384       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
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
xmm8           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x43340000, 0x0, 0x0}, v2_double = {0x4334000042340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0, 0x0, 0x34, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4234, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x43340000, 0x0, 0x0}, v2_int64 = {0x4334000042340000, 0x0}, uint128 = 0x4334000042340000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v8_half = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_float = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_double = {0x42200000435c0000, 0x4220000042200000}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42}, v8_int16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_int32 = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_int64 = {0x42200000435c0000, 0x4220000042200000}, uint128 = 0x422000004220000042200000435c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x28` and is now `0x0`. `rdx` was `0x28` and is now `0x555557d8e300`. `rsi` was `0xb4` and is now `0x555557d8e300`. `rdi` was `0x2d` and is now `0x555555651488`. `r8` was `0xff88ff39` and is now `0x555557defbe0`. `rip` was `0x55555555e507` and is now `0x55555555e50c`. The instruction is 5 bytes long (`e8 64 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 96: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e50c <main.main_Keep+42>:    call   0x55555555e5ab <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1751c            95516                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e511     <main.main_Keep+47>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x77e4, 0x67af, 0x82c3, 0x3fe6, 0xc548, 0x9d7e, 0xe43b, 0x3fef}, v8_half = {0x77e4, 0x67af, 0x82c3, 0x3fe6, 0xc548, 0x9d7e, 0xe43b, 0x3fef}, v4_float = {0x67af77e4, 0x3fe682c3, 0x9d7ec548, 0x3fefe43b}, v2_double = {0x3fe682c367af77e4, 0x3fefe43b9d7ec548}, v16_int8 = {0xe4, 0x77, 0xaf, 0x67, 0xc3, 0x82, 0xe6, 0x3f, 0x48, 0xc5, 0x7e, 0x9d, 0x3b, 0xe4, 0xef, 0x3f}, v8_int16 = {0x77e4, 0x67af, 0x82c3, 0x3fe6, 0xc548, 0x9d7e, 0xe43b, 0x3fef}, v4_int32 = {0x67af77e4, 0x3fe682c3, 0x9d7ec548, 0x3fefe43b}, v2_int64 = {0x3fe682c367af77e4, 0x3fefe43b9d7ec548}, uint128 = 0x3fefe43b9d7ec5483fe682c367af77e4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xc548, 0x9d7e, 0xe43b, 0x3fef, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc548, 0x9d7e, 0xe43b, 0x3fef, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x9d7ec548, 0x3fefe43b, 0x0, 0x0}, v2_double = {0x3fefe43b9d7ec548, 0x0}, v16_int8 = {0x48, 0xc5, 0x7e, 0x9d, 0x3b, 0xe4, 0xef, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc548, 0x9d7e, 0xe43b, 0x3fef, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x9d7ec548, 0x3fefe43b, 0x0, 0x0}, v2_int64 = {0x3fefe43b9d7ec548, 0x0}, uint128 = 0x3fefe43b9d7ec548}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v8_half = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_float = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_double = {0xffffffffe3f40000, 0x28000000000000}, v16_int8 = {0x0, 0x0, 0xf4, 0xe3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x28, 0x0}, v8_int16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_int32 = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_int64 = {0xffffffffe3f40000, 0x28000000000000}, uint128 = 0x28000000000000ffffffffe3f40000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0x1518, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v8_half = {0x1, 0x1518, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_float = {0x15180001, 0x0, 0xffd80000, 0xffd80000}, v2_double = {0x15180001, 0xffd80000ffd80000}, v16_int8 = {0x1, 0x0, 0x18, 0x15, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd8, 0xff, 0x0, 0x0, 0xd8, 0xff}, v8_int16 = {0x1, 0x1518, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_int32 = {0x15180001, 0x0, 0xffd80000, 0xffd80000}, v2_int64 = {0x15180001, 0xffd80000ffd80000}, uint128 = 0xffd80000ffd800000000000015180001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xf90c, 0x2c7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xf90c, 0x2c7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf90c0000, 0x2c7f, 0x0, 0x0}, v2_double = {0x2c7ff90c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0xf9, 0x7f, 0x2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xf90c, 0x2c7f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf90c0000, 0x2c7f, 0x0, 0x0}, v2_int64 = {0x2c7ff90c0000, 0x0}, uint128 = 0x2c7ff90c0000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffd80000, 0x0, 0x0, 0x0}, v2_double = {0xffd80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xffd8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffd80000, 0x0, 0x0, 0x0}, v2_int64 = {0xffd80000, 0x0}, uint128 = 0xffd80000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0xd34, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xd34, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd340000, 0x0, 0x0, 0x0}, v2_double = {0xd340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0xd, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xd34, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd340000, 0x0, 0x0, 0x0}, v2_int64 = {0xd340000, 0x0}, uint128 = 0xd340000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x2c80, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x2c80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x2c80, 0x0, 0x0}, v2_double = {0x2c8000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x2c80, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x2c80, 0x0, 0x0}, v2_int64 = {0x2c8000000000, 0x0}, uint128 = 0x2c8000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x1751c`. `rdx` was `0x555557d8e300` and is now `0x1`. `rsi` was `0x555557d8e300` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defbe0` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e50c` and is now `0x55555555e511`. The instruction is 5 bytes long (`e8 9a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e511 <main.main_Keep+47>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1751c            95516                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e511` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 69: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e597 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x1751c            95516                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 0e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 61, line 70: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1751c            95516                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 71: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e516 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1751c            95516                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e491     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e491`. The instruction is 6 bytes long (`0f 85 85 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 72: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e491 <main.main_Next+13>:    call   0x555555577a80 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe730     140737488348976        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e496     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1751c` and is now `0x0`. `rdx` was `0x1` and is now `0x5555556514d8`. `rdi` was `0x555555724de0` and is now `0x7fffffffe730`. `r10` was `0x2` and is now `0x0`. `r11` was `0x7ffff7d00740` and is now `0x0`. `rip` was `0x55555555e491` and is now `0x55555555e496`. The instruction is 5 bytes long (`e8 ea 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 61, line 73: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e496 <main.main_Next+18>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e49b     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe730` (with a sign that is -6352). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe730` and is now `0xff0e0c08`. `rip` was `0x55555555e496` and is now `0x55555555e49b`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 61, line 74: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e49b <main.main_Next+23>:    call   0x555555577a10 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a0     <main.main_Next+28>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6c0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe6c0, 0x7ffff4dbeb48}, v16_int8 = {0xc0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6c0, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6c0, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe6c0, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe6c0}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e49b` and is now `0x55555555e4a0`. The instruction is 5 bytes long (`e8 70 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 61, line 75: `call GetFrameTime wrt ..plt`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e4a0 <main.main_Next+28>:    call   0x55555555e640 <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4a5     <main.main_Next+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e4a0` and is now `0x55555555e4a5`. The instruction is 5 bytes long (`e8 9b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 61, line 76: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x55555555e4a5 <main.main_Next+33>:    mulss  xmm0,DWORD PTR [rip+0xe7b6c]        # 0x555555646019
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ad     <main.main_Next+41>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00001, 0x0, 0x0, 0x0}, v2_double = {0x40a00001, 0x0}, v16_int8 = {0x1, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00001, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00001, 0x0}, uint128 = 0x40a00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646019`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 300 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4a5` and is now `0x55555555e4ad`. The instruction is 8 bytes long (`f3 0f 59 05 6c 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646019` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 39 of 61, line 77: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Next+41>:    addss  xmm0,DWORD PTR [rip+0xe7b60]        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b5     <main.main_Next+49>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It calculates with the lowest float of each register: 5 + 45 = 50. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4ad` and is now `0x55555555e4b5`. The instruction is 8 bytes long (`f3 0f 58 05 60 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646015` (`Left`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 40 of 61, line 78: `xorps xmm1, xmm1`

*the left edge is 0*

```text
(gdb) x/i $rip
=> 0x55555555e4b5 <main.main_Next+49>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4b8     <main.main_Next+52>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x55555555e4b5` and is now `0x55555555e4b8`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 79: `ucomiss xmm0, xmm1`

*is the ball too far left?*

```text
(gdb) x/i $rip
=> 0x55555555e4b8 <main.main_Next+52>:    ucomiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bb     <main.main_Next+55>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: 50 and 0. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x55555555e4b8` and is now `0x55555555e4bb`. The instruction is 3 bytes long (`0f 2e c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 61, line 80: `jb .main_Bounce`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Next+55>:    jb     0x55555555e4c6 <main.main_Bounce>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4bd     <main.main_Next+57>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e4bb` and is now `0x55555555e4bd`. The instruction is 2 bytes long (`72 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 81: `ucomiss xmm0, [Edge]`

*is it too far right?*

```text
(gdb) x/i $rip
=> 0x55555555e4bd <main.main_Next+57>:    ucomiss xmm0,DWORD PTR [rip+0xe7b59]        # 0x55555564601d
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4c4     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564601d`. That is the place that we call `Edge`. It compares two floats: 50 and 600. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x55555555e4bd` and is now `0x55555555e4c4`. The instruction is 7 bytes long (`0f 2e 05 59 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564601d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 44 of 61, line 82: `jbe .main_Keep`

*no, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e4c4 <main.main_Next+64>:    jbe    0x55555555e4e2 <main.main_Keep>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e2     <main.main_Keep>    gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Keep`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e4c4` and is now `0x55555555e4e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 61, line 89: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555e4e2 <main.main_Keep>:    movss  DWORD PTR [rip+0xe7b2b],xmm0        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ea     <main.main_Keep+8>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x48    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 50.
- **Registers:**  `rip` was `0x55555555e4e2` and is now `0x55555555e4ea`. The instruction is 8 bytes long (`f3 0f 11 05 2b 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555646015` (`Left`) were `00 00 34 42` and are now `00 00 48 42`. The lowest byte stands first. As a float that is 50.

#### Step 46 of 61, line 90: `cvttss2si edi, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x55555555e4ea <main.main_Keep+8>:    cvttss2si edi,DWORD PTR [rip+0xe7b23]        # 0x555555646015
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4f2     <main.main_Keep+16>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646015
0x555555646015:    0x00    0x00    0x48    0x42
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646015`. That is the place that we call `Left`. It makes a whole number from the float 50. Everything behind the point is cut off, and `edi` becomes 50.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x32`. `rip` was `0x55555555e4ea` and is now `0x55555555e4f2`. The instruction is 8 bytes long (`f3 0f 2c 3d 23 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646015` (`Left`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 47 of 61, line 91: `mov esi, 180`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e4f2 <main.main_Keep+16>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4f7     <main.main_Keep+21>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb4`. `rip` was `0x55555555e4f2` and is now `0x55555555e4f7`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 61, line 92: `mov edx, 40`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4f7 <main.main_Keep+21>:    mov    edx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4fc     <main.main_Keep+26>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x55555555e4f7` and is now `0x55555555e4fc`. The instruction is 5 bytes long (`ba 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 61, line 93: `mov ecx, 40`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4fc <main.main_Keep+26>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e501     <main.main_Keep+31>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x28`. `rip` was `0x55555555e4fc` and is now `0x55555555e501`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 94: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e501 <main.main_Keep+31>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x28               40                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e507     <main.main_Keep+37>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e501` and is now `0x55555555e507`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 61, line 95: `call DrawRectangle wrt ..plt`

*draw the ball*

```text
(gdb) x/i $rip
=> 0x55555555e507 <main.main_Keep+37>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e300     93825034412800         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x555557d8e300     93825034412800         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e50c     <main.main_Keep+42>   gs_base 0x0                0
* r8  0x555557defbe0     93825034812384       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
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
xmm8           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x43340000, 0x0, 0x0}, v2_double = {0x4334000042480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0, 0x0, 0x34, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4248, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x43340000, 0x0, 0x0}, v2_int64 = {0x4334000042480000, 0x0}, uint128 = 0x4334000042480000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v8_half = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_float = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_double = {0x42200000435c0000, 0x4220000042200000}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42}, v8_int16 = {0x0, 0x435c, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_int32 = {0x435c0000, 0x42200000, 0x42200000, 0x42200000}, v2_int64 = {0x42200000435c0000, 0x4220000042200000}, uint128 = 0x422000004220000042200000435c0000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x28` and is now `0x0`. `rdx` was `0x28` and is now `0x555557d8e300`. `rsi` was `0xb4` and is now `0x555557d8e300`. `rdi` was `0x32` and is now `0x555555651488`. `r8` was `0xff88ff39` and is now `0x555557defbe0`. `rip` was `0x55555555e507` and is now `0x55555555e50c`. The instruction is 5 bytes long (`e8 64 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 61, line 96: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e50c <main.main_Keep+42>:    call   0x55555555e5ab <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1751c            95516                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e511     <main.main_Keep+47>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x910a, 0x9ef9, 0x4196, 0x3fe6, 0xc318, 0x4b80, 0x41e, 0x3feb}, v8_half = {0x910a, 0x9ef9, 0x4196, 0x3fe6, 0xc318, 0x4b80, 0x41e, 0x3feb}, v4_float = {0x9ef9910a, 0x3fe64196, 0x4b80c318, 0x3feb041e}, v2_double = {0x3fe641969ef9910a, 0x3feb041e4b80c318}, v16_int8 = {0xa, 0x91, 0xf9, 0x9e, 0x96, 0x41, 0xe6, 0x3f, 0x18, 0xc3, 0x80, 0x4b, 0x1e, 0x4, 0xeb, 0x3f}, v8_int16 = {0x910a, 0x9ef9, 0x4196, 0x3fe6, 0xc318, 0x4b80, 0x41e, 0x3feb}, v4_int32 = {0x9ef9910a, 0x3fe64196, 0x4b80c318, 0x3feb041e}, v2_int64 = {0x3fe641969ef9910a, 0x3feb041e4b80c318}, uint128 = 0x3feb041e4b80c3183fe641969ef9910a}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xc318, 0x4b80, 0x41e, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc318, 0x4b80, 0x41e, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4b80c318, 0x3feb041e, 0x0, 0x0}, v2_double = {0x3feb041e4b80c318, 0x0}, v16_int8 = {0x18, 0xc3, 0x80, 0x4b, 0x1e, 0x4, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc318, 0x4b80, 0x41e, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4b80c318, 0x3feb041e, 0x0, 0x0}, v2_int64 = {0x3feb041e4b80c318, 0x0}, uint128 = 0x3feb041e4b80c318}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v8_half = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_float = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_double = {0xffffffffe3f40000, 0x28000000000000}, v16_int8 = {0x0, 0x0, 0xf4, 0xe3, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x28, 0x0}, v8_int16 = {0x0, 0xe3f4, 0xffff, 0xffff, 0x0, 0x0, 0x0, 0x28}, v4_int32 = {0xe3f40000, 0xffffffff, 0x0, 0x280000}, v2_int64 = {0xffffffffe3f40000, 0x28000000000000}, uint128 = 0x28000000000000ffffffffe3f40000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1, 0x1450, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v8_half = {0x1, 0x1450, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_float = {0x14500001, 0x0, 0xffd80000, 0xffd80000}, v2_double = {0x14500001, 0xffd80000ffd80000}, v16_int8 = {0x1, 0x0, 0x50, 0x14, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd8, 0xff, 0x0, 0x0, 0xd8, 0xff}, v8_int16 = {0x1, 0x1450, 0x0, 0x0, 0x0, 0xffd8, 0x0, 0xffd8}, v4_int32 = {0x14500001, 0x0, 0xffd80000, 0xffd80000}, v2_int64 = {0x14500001, 0xffd80000ffd80000}, uint128 = 0xffd80000ffd800000000000014500001}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xf844, 0x317f, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xf844, 0x317f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf8440000, 0x317f, 0x0, 0x0}, v2_double = {0x317ff8440000, 0x0}, v16_int8 = {0x0, 0x0, 0x44, 0xf8, 0x7f, 0x31, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xf844, 0x317f, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf8440000, 0x317f, 0x0, 0x0}, v2_int64 = {0x317ff8440000, 0x0}, uint128 = 0x317ff8440000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0xdfc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xdfc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xdfc0000, 0x0, 0x0, 0x0}, v2_double = {0xdfc0000, 0x0}, v16_int8 = {0x0, 0x0, 0xfc, 0xd, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xdfc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xdfc0000, 0x0, 0x0, 0x0}, v2_int64 = {0xdfc0000, 0x0}, uint128 = 0xdfc0000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x3180, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x3180, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3180, 0x0, 0x0}, v2_double = {0x318000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x31, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x3180, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3180, 0x0, 0x0}, v2_int64 = {0x318000000000, 0x0}, uint128 = 0x318000000000}
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x1751c`. `rdx` was `0x555557d8e300` and is now `0x1`. `rsi` was `0x555557d8e300` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defbe0` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e50c` and is now `0x55555555e511`. The instruction is 5 bytes long (`e8 9a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e511 <main.main_Keep+47>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1751c            95516                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x555555646018:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e511` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+102
(gdb) continue
```

#### Step 54 of 61, line 84: `maxss xmm0, xmm1`

*not farther than the left edge*

```text
(gdb) x/i $rip
=> 0x55555555e4c6 <main.main_Bounce>:    maxss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4ca     <main.main_Bounce+4>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x555555646018:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44174000, 0x0, 0x0, 0x0}, v2_double = {0x44174000, 0x0}, v16_int8 = {0x0, 0x40, 0x17, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44174000, 0x0, 0x0, 0x0}, v2_int64 = {0x44174000, 0x0}, uint128 = 0x44174000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares 605 and 0, and keeps the larger one: 605.
- **Registers:**  `rip` was `0x55555555e4c6` and is now `0x55555555e4ca`. The instruction is 4 bytes long (`f3 0f 5f c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 85: `minss xmm0, [Edge]`

*not farther than the right edge*

```text
(gdb) x/i $rip
=> 0x55555555e4ca <main.main_Bounce+4>:    minss  xmm0,DWORD PTR [rip+0xe7b4b]        # 0x55555564601d
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4d2     <main.main_Bounce+1…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555564601d
0x55555564601d:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x555555646018:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555564601d`. That is the place that we call `Edge`. It compares 605 and 600, and keeps the smaller one: 600.
- **Registers:**  `rip` was `0x55555555e4ca` and is now `0x55555555e4d2`. The instruction is 8 bytes long (`f3 0f 5d 05 4b 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555564601d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 56 of 61, line 86: `subss xmm1, [Speed]`

*0 minus the speed*

```text
(gdb) x/i $rip
=> 0x55555555e4d2 <main.main_Bounce+12>:    subss  xmm1,DWORD PTR [rip+0xe7b3f]        # 0x555555646019
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4da     <main.main_Bounce+2…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x555555646018:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646019`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0 − 300 = -300. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555e4d2` and is now `0x55555555e4da`. The instruction is 8 bytes long (`f3 0f 5c 0d 3f 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646019` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 57 of 61, line 87: `movss [Speed], xmm1`

*turns it around*

```text
(gdb) x/i $rip
=> 0x55555555e4da <main.main_Bounce+20>:    movss  DWORD PTR [rip+0xe7b37],xmm1        # 0x555555646019
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e4e2     <main.main_Keep>    gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646019
0x555555646019:    0x00    0x00    0x96    0xc3
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x555555646018:    0x44    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646019`. That is the place that we call `Speed`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Speed]`. The number is -300.
- **Registers:**  `rip` was `0x55555555e4da` and is now `0x55555555e4e2`. The instruction is 8 bytes long (`f3 0f 11 0d 37 7b 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555646019` (`Speed`) were `00 00 96 43` and are now `00 00 96 c3`. The lowest byte stands first. As a float that is -300.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+43
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+182
(gdb) continue
```

#### Step 58 of 61, line 99: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e516 <main.main_Close>:    call   0x55555557f950 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555e51b
(gdb) continue
[LWP 95535 exited]
[LWP 95534 exited]
[LWP 95533 exited]
[LWP 95532 exited]
[LWP 95527 exited]
[LWP 95528 exited]
[LWP 95529 exited]
[LWP 95531 exited]
[LWP 95536 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674040     93824993411136         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e51b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x555555646018:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x555555646020:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe61c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe61c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe61c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe61c, 0x0}, v16_int8 = {0x1c, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe61c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe61c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe61c, 0x0}, uint128 = 0x7fffffffe61c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v8_half = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v4_float = {0x556c0990, 0x5555, 0x556c0e80, 0x5555}, v2_double = {0x5555556c0990, 0x5555556c0e80}, v16_int8 = {0x90, 0x9, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0xe, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x990, 0x556c, 0x5555, 0x0, 0xe80, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556c0990, 0x5555, 0x556c0e80, 0x5555}, v2_int64 = {0x5555556c0990, 0x5555556c0e80}, uint128 = 0x5555556c0e8000005555556c0990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x5555556c1370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x13, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x5555556c1370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c000005555556c1370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v8_half = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_float = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_double = {0x5555556bbe60, 0x5555556c2110}, v16_int8 = {0x60, 0xbe, 0x6b, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x21, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_int64 = {0x5555556bbe60, 0x5555556c2110}, uint128 = 0x5555556c211000005555556bbe60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v8_half = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v4_float = {0x556c2660, 0x5555, 0x556c2cc0, 0x5555}, v2_double = {0x5555556c2660, 0x5555556c2cc0}, v16_int8 = {0x60, 0x26, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x2c, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x2660, 0x556c, 0x5555, 0x0, 0x2cc0, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556c2660, 0x5555, 0x556c2cc0, 0x5555}, v2_int64 = {0x5555556c2660, 0x5555556c2cc0}, uint128 = 0x5555556c2cc000005555556c2660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v8_half = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_float = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_double = {0x5555556bbe60, 0x5555556c2110}, v16_int8 = {0x60, 0xbe, 0x6b, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x21, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xbe60, 0x556b, 0x5555, 0x0, 0x2110, 0x556c, 0x5555, 0x0}, v4_int32 = {0x556bbe60, 0x5555, 0x556c2110, 0x5555}, v2_int64 = {0x5555556bbe60, 0x5555556c2110}, uint128 = 0x5555556c211000005555556bbe60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x5555556c1370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x13, 0x6c, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x1370, 0x556c, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x556c1370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x5555556c1370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c000005555556c1370}
```

- **What:** It calls a function that we did not write: `CloseWindow wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x1751c` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674040`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x97` and is now `0x0`. `rip` was `0x55555555e516` and is now `0x55555555e51b`. The instruction is 5 bytes long (`e8 35 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 61, line 101: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e51b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555e51d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x555555646018:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e51b` and is now `0x55555555e51d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 61, line 102: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e51d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x55555555e521     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x000055555555e460    0x00007fffffffe890
0x7fffffffe868:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x555555646018:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** `rsp` held `0x7fffffffe830`. The processor calculates 0x7fffffffe830 + 8 = 0x7fffffffe838 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `rip` was `0x55555555e51d` and is now `0x55555555e521`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 61, line 103: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555e521 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x000055555555e460
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
0x7fffffffe870:    0x0000000000000000    0xcd1f5cc60c6f6540
(gdb) x/17xb 0x555555646010
0x555555646010:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x555555646018:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x555555646020:    0x44
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `rip` was `0x55555555e521` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `press.asm`: the source code

```nasm
;
; FILE: press.asm
;
; DESCRIPTION:
; Two ways to ask for a key.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GOLD                          equ 0xFF32BEFA                    ; warm yellow
SPACE                         equ 32                            ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Press", 0                                          ; title of the window
Held:
  dd        0                                                   ; pictures with the key down
Pressed:
  dd        0                                                   ; how often it was pressed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the space bar in two ways.
;
; @details The upper row counts pictures, the lower one counts presses.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  mov       edi, SPACE                                          ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held down?
  movzx     eax, al                                             ; 0 or 1
  add       [Held], eax                                         ; count the picture
  mov       edi, SPACE                                          ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  movzx     eax, al                                             ; 0 or 1
  add       [Pressed], eax                                      ; count the press
  xor       ebx, ebx                                            ; begin with mark 0
.main_Upper:
  cmp       ebx, [Held]                                         ; compare with the counter
  jge       .main_Upper_Done                                    ; all are drawn
  imul      edi, ebx, 12                                        ; 12 pixels for each mark
  add       edi, 40                                             ; the first one begins here
  mov       esi, 100                                            ; load the row
  mov       edx, 8                                              ; load the width
  mov       ecx, 60                                             ; load the height
  mov       r8d, GOLD                                           ; load the color
  call      DrawRectangle wrt ..plt                             ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Upper                                         ; repeat
.main_Upper_Done:
  xor       ebx, ebx                                            ; begin with mark 0
.main_Lower:
  cmp       ebx, [Pressed]                                      ; compare with the counter
  jge       .main_Lower_Done                                    ; all are drawn
  imul      edi, ebx, 12                                        ; 12 pixels for each mark
  add       edi, 40                                             ; the first one begins here
  mov       esi, 220                                            ; load the row
  mov       edx, 8                                              ; load the width
  mov       ecx, 60                                             ; load the height
  mov       r8d, GREEN                                          ; load the color
  call      DrawRectangle wrt ..plt                             ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Lower                                         ; repeat
.main_Lower_Done:
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern IsKeyDown`                                        | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 22       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 23       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 25       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 27       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `GOLD equ 0xFF32BEFA`                                     | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `SPACE equ 32`                                            | It gives a number a name: `SPACE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 39       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 40       | `db "Press", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `Held:`                                                   | A name for the memory that follows. In the code, `Held` is the address of its first byte, and `[Held]` is what lies there. |
| 42       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `Pressed:`                                                | A name for the memory that follows. In the code, `Pressed` is the address of its first byte, and `[Pressed]` is what lies there. |
| 44       | `dd 0`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 50       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                                                   | The function `main` begins here. What it does: Counts the space bar in two ways. |
| 61       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 64       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 65       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 68       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 70       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 72       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 73       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 75       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `mov edi, SPACE`                                          | It puts the number `SPACE` (that is 32) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 77       | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 78       | `movzx eax, al`                                           | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 79       | `add [Held], eax`                                         | It adds the number in `eax` to the memory at the place that is called `Held` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 80       | `mov edi, SPACE`                                          | It puts the number `SPACE` (that is 32) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 81       | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 82       | `movzx eax, al`                                           | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 83       | `add [Pressed], eax`                                      | It adds the number in `eax` to the memory at the place that is called `Pressed` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 84       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 85       | `.main_Upper:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Upper`. |
| 86       | `cmp ebx, [Held]`                                         | It compares the number in `ebx` (4 bytes) with the number in memory at the place that is called `Held`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 87       | `jge .main_Upper_Done`                                    | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Upper_Done`. If no, it simply goes on with the next line. |
| 88       | `imul edi, ebx, 12`                                       | It multiplies the number in `ebx` by 12 and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 89       | `add edi, 40`                                             | It adds the number 40 to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 90       | `mov esi, 100`                                            | It puts the number 100 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 91       | `mov edx, 8`                                              | It puts the number 8 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov ecx, 60`                                             | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 93       | `mov r8d, GOLD`                                           | It puts the number `GOLD` (that is 0xFF32BEFA) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 94       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 95       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 96       | `jmp .main_Upper`                                         | It jumps to `.main_Upper`, always, without a question. The program goes on there. No flag changes. |
| 97       | `.main_Upper_Done:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Upper_Done`. |
| 98       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 99       | `.main_Lower:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lower`. |
| 100      | `cmp ebx, [Pressed]`                                      | It compares the number in `ebx` (4 bytes) with the number in memory at the place that is called `Pressed`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 101      | `jge .main_Lower_Done`                                    | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Lower_Done`. If no, it simply goes on with the next line. |
| 102      | `imul edi, ebx, 12`                                       | It multiplies the number in `ebx` by 12 and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 103      | `add edi, 40`                                             | It adds the number 40 to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 104      | `mov esi, 220`                                            | It puts the number 220 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 105      | `mov edx, 8`                                              | It puts the number 8 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 106      | `mov ecx, 60`                                             | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 107      | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 108      | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 109      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 110      | `jmp .main_Lower`                                         | It jumps to `.main_Lower`, always, without a question. The program goes on there. No flag changes. |
| 111      | `.main_Lower_Done:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lower_Done`. |
| 112      | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 113      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 114      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 115      | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 116      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 117      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 118      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 119      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 125      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `press` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK068
$ nasm -f elf64 press.asm
$ gcc press.o -o press -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./press
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e460 in main ()
(gdb) x/i $rip
=> 0x55555555e460 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 68 press
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 194, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e461     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x000055555555e460
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x555555646018:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7f8` becomes `0x7fffffffe7f0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e461`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 194, line 63: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e461 <main+1>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e466     <main+6>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x000055555555e460
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/14xb 0x555555646010
0x555555646010:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x555555646018:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e461` and is now `0x55555555e466`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 2 of the 194 steps of `press`.** You find all of them in the extra book [48-time.pdf](../textbook/steps/48-time.pdf).

---

## More Programs

The extra book [48-time.pdf](../textbook/steps/48-time.pdf) shows the steps of the other programs of this chapter, too: `blink` (589), `broken` (28), `chase` (209), `diagonal` (169), `door` (198), `fixed` (28).

[Back to Week 68](WEEK068.md)
