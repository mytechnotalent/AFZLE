# Week 66a: Every Line and Every Step in GDB

This is the second notebook of [Week 66](WEEK066.md), *A Window with raylib: Frames, Pixels and Coordinates*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `window.asm`: the source code

```nasm
;
; FILE: window.asm
;
; DESCRIPTION:
; Opens a window and writes a text into it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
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
  db        "My first window", 0                                ; title of the window
Text:
  db        "Hello, window", 0                                  ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a window until somebody closes it.
;
; @details Each round of the loop draws one picture.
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
  lea       rdi, [Text]                                         ; load address of the text
  mov       esi, 180                                            ; column
  mov       edx, 180                                            ; row
  mov       ecx, 40                                             ; size of the letters
  mov       r8d, GREEN                                          ; color
  call      DrawText wrt ..plt                                  ; draw the text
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
| 17       | `extern DrawText`                                         | `DrawText` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "My first window", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 38       | `db "Hello, window", 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                                                   | The function `main` begins here. What it does: Shows a window until somebody closes it. |
| 55       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 57       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 58       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 62       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 64       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 67       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 69       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov esi, 180`                                            | It puts the number 180 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 72       | `mov edx, 180`                                            | It puts the number 180 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 73       | `mov ecx, 40`                                             | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 74       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 75       | `call DrawText wrt ..plt`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 78       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 79       | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `window` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK066
$ nasm -f elf64 window.asm
$ gcc window.o -o window -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./window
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
$ ./step.sh 66 window
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 28, line 56: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e464     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `rsp` held `0x7fffffffe898`. The processor calculates 0x7fffffffe898 − 8 = 0x7fffffffe890 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 57: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e464 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e469     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e464` and is now `0x55555555e469`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 58: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e469 <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e46e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe9c8` (with a sign that is -5688). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9c8` and is now `0x190`. `rip` was `0x55555555e469` and is now `0x55555555e46e`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 28, line 59: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e46e <main+14>:    lea    rdx,[rip+0xe7b9b]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e475     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe9d8` and is now `0x555555646010`. `rip` was `0x55555555e46e` and is now `0x55555555e475`. The instruction is 7 bytes long (`48 8d 15 9b 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 60: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e475 <main+21>:    call   0x55555555e4d0 <InitWindow>
(gdb) nexti
[New LWP 95049]
[New LWP 95050]
[New LWP 95051]
[New LWP 95052]
[New LWP 95053]
[New LWP 95054]
[New LWP 95055]
[New LWP 95056]
[New LWP 95057]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e47a     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x55555555e475` and is now `0x55555555e47a`. The instruction is 5 bytes long (`e8 56 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 28, line 61: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47a <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e47f     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47a` and is now `0x55555555e47f`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 28, line 62: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e47f <main+31>:    call   0x55555555e5fa <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e484
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e47f` and is now `0x55555555e484`. The instruction is 5 bytes long (`e8 76 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 28, line 64: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e537 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ae 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 28, line 65: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 28, line 66: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4c4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e48d`. The instruction is 2 bytes long (`75 37`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 67: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e48d <main.main_Next+9>:    call   0x555555577a40 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e492     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514d8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe790`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x202` and is now `0x0`. `rip` was `0x55555555e48d` and is now `0x55555555e492`. The instruction is 5 bytes long (`e8 ae 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 28, line 68: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e492 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e497     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe790` (with a sign that is -6256). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe790` and is now `0xff0e0c08`. `rip` was `0x55555555e492` and is now `0x55555555e497`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 69: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e497 <main.main_Next+19>:    call   0x5555555779d0 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e49c     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe6c0`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e497` and is now `0x55555555e49c`. The instruction is 5 bytes long (`e8 34 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 28, line 70: `lea rdi, [Text]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x55555555e49c <main.main_Next+24>:    lea    rdi,[rip+0xe7b7d]        # 0x555555646020
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555646020     93824993222688         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4a3     <main.main_Next+31>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646020` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x555555646020`. `rip` was `0x55555555e49c` and is now `0x55555555e4a3`. The instruction is 7 bytes long (`48 8d 3d 7d 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 28, line 71: `mov esi, 180`

*column*

```text
(gdb) x/i $rip
=> 0x55555555e4a3 <main.main_Next+31>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555646020     93824993222688         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4a8     <main.main_Next+36>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xb4`. `rip` was `0x55555555e4a3` and is now `0x55555555e4a8`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 72: `mov edx, 180`

*row*

```text
(gdb) x/i $rip
=> 0x55555555e4a8 <main.main_Next+36>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xb4               180                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555646020     93824993222688         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4ad     <main.main_Next+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x55555555e4a8` and is now `0x55555555e4ad`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 73: `mov ecx, 40`

*size of the letters*

```text
(gdb) x/i $rip
=> 0x55555555e4ad <main.main_Next+41>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0xb4               180                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555646020     93824993222688         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4b2     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x28`. `rip` was `0x55555555e4ad` and is now `0x55555555e4b2`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 28, line 74: `mov r8d, GREEN`

*color*

```text
(gdb) x/i $rip
=> 0x55555555e4b2 <main.main_Next+46>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0xb4               180                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555646020     93824993222688         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4b8     <main.main_Next+52>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e4b2` and is now `0x55555555e4b8`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 28, line 75: `call DrawText wrt ..plt`

*draw the text*

```text
(gdb) x/i $rip
=> 0x55555555e4b8 <main.main_Next+52>:    call   0x5555555bad60 <DrawText>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x5555576bca70     93825027263088         cs     0x33               51
  rbx 0x0                0                    * r10 0xff88ff39         4287168313             ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d887b0     93825034389424         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x555557d8e450     93825034413136         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4bd     <main.main_Next+57>   gs_base 0x0                0
* r8  0x555557defd10     93825034812688       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `DrawText wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x28` and is now `0x0`. `rdx` was `0xb4` and is now `0x555557d887b0`. `rsi` was `0xb4` and is now `0x555557d8e450`. `rdi` was `0x555555646020` and is now `0x555555651488`. `r8` was `0xff88ff39` and is now `0x555557defd10`. `r9` was `0x1` and is now `0x5555576bca70`. `r10` was `0x7fffffffe6c0` and is now `0xff88ff39`. `rip` was `0x55555555e4b8` and is now `0x55555555e4bd`. The instruction is 5 bytes long (`e8 a3 c8 05 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 28, line 76: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e4bd <main.main_Next+57>:    call   0x55555555e54b <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x17334            95028                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c2     <main.main_Next+62>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x17334`. `rdx` was `0x555557d887b0` and is now `0x1`. `rsi` was `0x555557d8e450` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defd10` and is now `0x0`. `r9` was `0x5555576bca70` and is now `0x0`. `r10` was `0xff88ff39` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e4bd` and is now `0x55555555e4c2`. The instruction is 5 bytes long (`e8 89 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 28, line 77: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e4c2 <main.main_Next+62>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x17334            95028                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e4c2` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 28, line 64: `call WindowShouldClose wrt ..plt`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e537 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x17334            95028                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ae 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 28, line 65: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17334            95028                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 66: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4c4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17334            95028                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c4     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e4c4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 79: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e4c4 <main.main_Close>:    call   0x55555557f910 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555e4c9
(gdb) continue
[LWP 95055 exited]
[LWP 95054 exited]
[LWP 95053 exited]
[LWP 95056 exited]
[LWP 95051 exited]
[LWP 95049 exited]
[LWP 95052 exited]
[LWP 95050 exited]
[LWP 95057 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674040     93824993411136         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x17334` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674040`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x55555555e4c4` and is now `0x55555555e4c9`. The instruction is 5 bytes long (`e8 47 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 81: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e4c9 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4cb     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e4c9` and is now `0x55555555e4cb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555e4cf     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x000055555555e460    0x00007fffffffe8f0
0x7fffffffe8c8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `rsp` held `0x7fffffffe890`. The processor calculates 0x7fffffffe890 + 8 = 0x7fffffffe898 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe890` and is now `0x7fffffffe898`. `rip` was `0x55555555e4cb` and is now `0x55555555e4cf`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 83: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555e4cf <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
0x7fffffffe8d0:    0x0000000000000000    0x1c764382abeaf125
(gdb) x/30xb 0x555555646010
0x555555646010:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x555555646018:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x555555646020:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x555555646028:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555e4cf` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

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

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one green box in every picture.
;
; @details The order of the calls is always the same.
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
  mov       edi, 270                                            ; left edge
  mov       esi, 150                                            ; top edge
  mov       edx, 100                                            ; width
  mov       ecx, 100                                            ; height
  mov       r8d, GREEN                                          ; color
  call      DrawRectangle wrt ..plt                             ; draw the box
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
| 19       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `GREEN equ 0xFF88FF39`                                    | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Order", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                                                   | The function `main` begins here. What it does: Draws one green box in every picture. |
| 53       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 56       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 57       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 60       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 62       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 64       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 65       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 67       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `mov edi, 270`                                            | It puts the number 270 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 69       | `mov esi, 150`                                            | It puts the number 150 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 70       | `mov edx, 100`                                            | It puts the number 100 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 71       | `mov ecx, 100`                                            | It puts the number 100 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 76       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 77       | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 78       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 79       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 87       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK066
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
$ ./step.sh 66 order
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 28, line 54: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e464     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `rsp` held `0x7fffffffe898`. The processor calculates 0x7fffffffe898 − 8 = 0x7fffffffe890 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 55: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e464 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e469     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e464` and is now `0x55555555e469`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 56: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e469 <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e46e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe9c8` (with a sign that is -5688). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9c8` and is now `0x190`. `rip` was `0x55555555e469` and is now `0x55555555e46e`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 28, line 57: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e46e <main+14>:    lea    rdx,[rip+0xe7b9b]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e475     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe9d8` and is now `0x555555646010`. `rip` was `0x55555555e46e` and is now `0x55555555e475`. The instruction is 7 bytes long (`48 8d 15 9b 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 58: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e475 <main+21>:    call   0x55555555e4d0 <InitWindow>
(gdb) nexti
[New LWP 95135]
[New LWP 95136]
[New LWP 95137]
[New LWP 95138]
[New LWP 95139]
[New LWP 95140]
[New LWP 95141]
[New LWP 95142]
[New LWP 95146]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e47a     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x55555555e475` and is now `0x55555555e47a`. The instruction is 5 bytes long (`e8 56 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 28, line 59: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47a <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e47f     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47a` and is now `0x55555555e47f`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 28, line 60: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e47f <main+31>:    call   0x55555555e5fa <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e484
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e47f` and is now `0x55555555e484`. The instruction is 5 bytes long (`e8 76 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 28, line 62: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e537 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ae 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 28, line 63: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 28, line 64: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e48d`. The instruction is 2 bytes long (`75 35`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 65: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e48d <main.main_Next+9>:    call   0x555555577a40 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e492     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514b8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe790`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x206` and is now `0x0`. `rip` was `0x55555555e48d` and is now `0x55555555e492`. The instruction is 5 bytes long (`e8 ae 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 28, line 66: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e492 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e497     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe790` (with a sign that is -6256). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe790` and is now `0xff0e0c08`. `rip` was `0x55555555e492` and is now `0x55555555e497`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 67: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e497 <main.main_Next+19>:    call   0x5555555779d0 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e49c     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514b8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe6c0`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e497` and is now `0x55555555e49c`. The instruction is 5 bytes long (`e8 34 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 28, line 68: `mov edi, 270`

*left edge*

```text
(gdb) x/i $rip
=> 0x55555555e49c <main.main_Next+24>:    mov    edi,0x10e
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x10e              270                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4a1     <main.main_Next+29>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 270 (in hex `0x10e`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x10e`. `rip` was `0x55555555e49c` and is now `0x55555555e4a1`. The instruction is 5 bytes long (`bf 0e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 28, line 69: `mov esi, 150`

*top edge*

```text
(gdb) x/i $rip
=> 0x55555555e4a1 <main.main_Next+29>:    mov    esi,0x96
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x10e              270                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4a6     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 150 (in hex `0x96`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x96`. `rip` was `0x55555555e4a1` and is now `0x55555555e4a6`. The instruction is 5 bytes long (`be 96 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 70: `mov edx, 100`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4a6 <main.main_Next+34>:    mov    edx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x64               100                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x10e              270                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4ab     <main.main_Next+39>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x64`. `rip` was `0x55555555e4a6` and is now `0x55555555e4ab`. The instruction is 5 bytes long (`ba 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 71: `mov ecx, 100`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4ab <main.main_Next+39>:    mov    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x64               100                    r11 0x1                1                      ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x10e              270                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4b0     <main.main_Next+44>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x64`. `rip` was `0x55555555e4ab` and is now `0x55555555e4b0`. The instruction is 5 bytes long (`b9 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 28, line 72: `mov r8d, GREEN`

*color*

```text
(gdb) x/i $rip
=> 0x55555555e4b0 <main.main_Next+44>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x64               100                    r11 0x1                1                      ds     0x0                0
  rdx 0x64               100                    r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x10e              270                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4b6     <main.main_Next+50>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x55555555e4b0` and is now `0x55555555e4b6`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 28, line 73: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x55555555e4b6 <main.main_Next+50>:    call   0x5555555a0330 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e450     93825034413136         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x555557d8e450     93825034413136         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4bb     <main.main_Next+55>   gs_base 0x0                0
* r8  0x555557defd10     93825034812688       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x64` and is now `0x0`. `rdx` was `0x64` and is now `0x555557d8e450`. `rsi` was `0x96` and is now `0x555557d8e450`. `rdi` was `0x10e` and is now `0x555555651468`. `r8` was `0xff88ff39` and is now `0x555557defd10`. `rip` was `0x55555555e4b6` and is now `0x55555555e4bb`. The instruction is 5 bytes long (`e8 75 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 28, line 74: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e4bb <main.main_Next+55>:    call   0x55555555e54b <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x17399            95129                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c0     <main.main_Next+60>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17399`. `rdx` was `0x555557d8e450` and is now `0x1`. `rsi` was `0x555557d8e450` and is now `0x0`. `rdi` was `0x555555651468` and is now `0x555555724de0`. `r8` was `0x555557defd10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe6c0` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e4bb` and is now `0x55555555e4c0`. The instruction is 5 bytes long (`e8 8b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 28, line 75: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e4c0 <main.main_Next+60>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x17399            95129                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e4c0` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 28, line 62: `call WindowShouldClose wrt ..plt`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e537 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x17399            95129                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 ae 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 28, line 63: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17399            95129                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 64: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e4c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17399            95129                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c2     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e4c2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 77: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e4c2 <main.main_Close>:    call   0x55555557f910 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555e4c7
(gdb) continue
[LWP 95142 exited]
[LWP 95140 exited]
[LWP 95141 exited]
[LWP 95139 exited]
[LWP 95135 exited]
[LWP 95138 exited]
[LWP 95137 exited]
[LWP 95136 exited]
[LWP 95146 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674020     93824993411104         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x17399` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674020`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x55555555e4c2` and is now `0x55555555e4c7`. The instruction is 5 bytes long (`e8 49 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 79: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e4c7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x55555555e4c9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e4c7` and is now `0x55555555e4c9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 80: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e4c9 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555e4cd     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x000055555555e460    0x00007fffffffe8f0
0x7fffffffe8c8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `rsp` held `0x7fffffffe890`. The processor calculates 0x7fffffffe890 + 8 = 0x7fffffffe898 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe890` and is now `0x7fffffffe898`. `rip` was `0x55555555e4c9` and is now `0x55555555e4cd`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 81: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555e4cd <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674020     93824993411104         r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x000055555555e460
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
0x7fffffffe8d0:    0x0000000000000000    0x69583fc3ff345611
(gdb) x/6xb 0x555555646010
0x555555646010:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555e4cd` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `house.asm`: the source code

```nasm
;
; FILE: house.asm
;
; DESCRIPTION:
; Draws a house out of simple shapes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawCircle                                               ; draws a filled circle
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
GRAY                          equ 0xFF5A5446                    ; dark gray
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
Radius:
  dd        34.0                                                ; from the center to the edge

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a wall, a door, a window, the moon and the ground.
;
; @details What is drawn later covers what was drawn before.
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
  mov       edi, 0                                              ; left edge
  mov       esi, 320                                            ; top edge
  mov       edx, 640                                            ; width
  mov       ecx, 80                                             ; height
  mov       r8d, GRAY                                           ; the ground
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 220                                            ; left edge
  mov       esi, 180                                            ; top edge
  mov       edx, 200                                            ; width
  mov       ecx, 140                                            ; height
  mov       r8d, RED                                            ; the wall
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 250                                            ; left edge
  mov       esi, 240                                            ; top edge
  mov       edx, 50                                             ; width
  mov       ecx, 80                                             ; height
  mov       r8d, NIGHT                                          ; the door
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 340                                            ; left edge
  mov       esi, 210                                            ; top edge
  mov       edx, 50                                             ; width
  mov       ecx, 40                                             ; height
  mov       r8d, GOLD                                           ; the window
  call      DrawRectangle wrt ..plt                             ; draw the box
  mov       edi, 540                                            ; column of the center
  mov       esi, 80                                             ; row of the center
  movss     xmm0, [Radius]                                      ; the first float
  mov       edx, WHITE                                          ; the third whole number
  call      DrawCircle wrt ..plt                                ; draw the moon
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
| 17       | `extern DrawCircle`                                       | `DrawCircle` is not in this file. The linker finds it in a library. |
| 18       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `RED equ 0xFF3C28E6`                                      | It gives a number a name: `RED` means `0xFF3C28E6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GOLD equ 0xFF32BEFA`                                     | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `GRAY equ 0xFF5A5446`                                     | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `WHITE equ 0xFFEEF0EB`                                    | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 39       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 40       | `db "House", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `Radius:`                                                 | A name for the memory that follows. In the code, `Radius` is the address of its first byte, and `[Radius]` is what lies there. |
| 42       | `dd 34.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 48       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `main:`                                                   | The function `main` begins here. What it does: Draws a wall, a door, a window, the moon and the ground. |
| 59       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 60       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 61       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 62       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 63       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 66       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 73       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `mov edi, 0`                                              | It puts the number 0 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 75       | `mov esi, 320`                                            | It puts the number 320 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 76       | `mov edx, 640`                                            | It puts the number 640 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 77       | `mov ecx, 80`                                             | It puts the number 80 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 78       | `mov r8d, GRAY`                                           | It puts the number `GRAY` (that is 0xFF5A5446) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 79       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `mov edi, 220`                                            | It puts the number 220 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 81       | `mov esi, 180`                                            | It puts the number 180 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 82       | `mov edx, 200`                                            | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 83       | `mov ecx, 140`                                            | It puts the number 140 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 84       | `mov r8d, RED`                                            | It puts the number `RED` (that is 0xFF3C28E6) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 85       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 86       | `mov edi, 250`                                            | It puts the number 250 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 87       | `mov esi, 240`                                            | It puts the number 240 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 88       | `mov edx, 50`                                             | It puts the number 50 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 89       | `mov ecx, 80`                                             | It puts the number 80 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 90       | `mov r8d, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 91       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 92       | `mov edi, 340`                                            | It puts the number 340 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 93       | `mov esi, 210`                                            | It puts the number 210 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 94       | `mov edx, 50`                                             | It puts the number 50 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 95       | `mov ecx, 40`                                             | It puts the number 40 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 96       | `mov r8d, GOLD`                                           | It puts the number `GOLD` (that is 0xFF32BEFA) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 97       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 98       | `mov edi, 540`                                            | It puts the number 540 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 99       | `mov esi, 80`                                             | It puts the number 80 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 100      | `movss xmm0, [Radius]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Radius` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 101      | `mov edx, WHITE`                                          | It puts the number `WHITE` (that is 0xFFEEF0EB) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 102      | `call DrawCircle wrt ..plt`                               | It calls the function `DrawCircle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawCircle`. When `DrawCircle` is done, its `ret` comes back to the next line. What `DrawCircle` does: draws a filled circle. The words `wrt ..plt` let the linker find it in a library. |
| 103      | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 104      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 105      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 106      | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 107      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 108      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 109      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 110      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 116      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `house` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK066
$ nasm -f elf64 house.asm
$ gcc house.o -o house -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./house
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
$ ./step.sh 66 house
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 51, line 60: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe968     140737488349544        r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x7fffffffe958     140737488349528        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e464     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 8 = 0x7fffffffe820 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 51, line 61: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e464 <main+4>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe968     140737488349544        r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x7fffffffe958     140737488349528        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e469     <main+9>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e464` and is now `0x55555555e469`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 51, line 62: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e469 <main+9>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe968     140737488349544        r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e46e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe958` (with a sign that is -5800). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe958` and is now `0x190`. `rip` was `0x55555555e469` and is now `0x55555555e46e`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 51, line 63: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e46e <main+14>:    lea    rdx,[rip+0xe7b9b]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e475     <main+21>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe968` and is now `0x555555646010`. `rip` was `0x55555555e46e` and is now `0x55555555e475`. The instruction is 7 bytes long (`48 8d 15 9b 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 51, line 64: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e475 <main+21>:    call   0x55555555e550 <InitWindow>
(gdb) nexti
[New LWP 95029]
[New LWP 95031]
[New LWP 95032]
[New LWP 95033]
[New LWP 95034]
[New LWP 95035]
[New LWP 95036]
[New LWP 95037]
[New LWP 95038]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e47a     <main+26>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x55555555e475` and is now `0x55555555e47a`. The instruction is 5 bytes long (`e8 d6 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 51, line 65: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e47a <main+26>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e47f     <main+31>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e47a` and is now `0x55555555e47f`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 51, line 66: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e47f <main+31>:    call   0x55555555e67a <SetTargetFPS>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555e484
(gdb) continue
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e47f` and is now `0x55555555e484`. The instruction is 5 bytes long (`e8 f6 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 51, line 68: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e5b7 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 2e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 51, line 69: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 51, line 70: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e542 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e491     <main.main_Next+13>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e491`. The instruction is 6 bytes long (`0f 85 b1 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 51, line 71: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e491 <main.main_Next+13>:    call   0x555555577ac0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe720     140737488348960        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e496     <main.main_Next+18>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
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
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514d8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe720`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x202` and is now `0x0`. `rip` was `0x55555555e491` and is now `0x55555555e496`. The instruction is 5 bytes long (`e8 2a 96 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 51, line 72: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e496 <main.main_Next+18>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514d8     93824993268952         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e49b     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe720` (with a sign that is -6368). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe720` and is now `0xff0e0c08`. `rip` was `0x55555555e496` and is now `0x55555555e49b`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 51, line 73: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e49b <main.main_Next+23>:    call   0x555555577a50 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4a0     <main.main_Next+28>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6b0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6b0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6b0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6b0, 0x7ffff4dbe82f}, v16_int8 = {0xb0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6b0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6b0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6b0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6b0}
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
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514d8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe650`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e49b` and is now `0x55555555e4a0`. The instruction is 5 bytes long (`e8 b0 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 51, line 74: `mov edi, 0`

*left edge*

```text
(gdb) x/i $rip
=> 0x55555555e4a0 <main.main_Next+28>:    mov    edi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4a5     <main.main_Next+33>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0` into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x55555555e4a0` and is now `0x55555555e4a5`. The instruction is 5 bytes long (`bf 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 51, line 75: `mov esi, 320`

*top edge*

```text
(gdb) x/i $rip
=> 0x55555555e4a5 <main.main_Next+33>:    mov    esi,0x140
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x140              320                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4aa     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 320 (in hex `0x140`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x140`. `rip` was `0x55555555e4a5` and is now `0x55555555e4aa`. The instruction is 5 bytes long (`be 40 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 51, line 76: `mov edx, 640`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4aa <main.main_Next+38>:    mov    edx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x280              640                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x140              320                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4af     <main.main_Next+43>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 640 (in hex `0x280`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x280`. `rip` was `0x55555555e4aa` and is now `0x55555555e4af`. The instruction is 5 bytes long (`ba 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 51, line 77: `mov ecx, 80`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4af <main.main_Next+43>:    mov    ecx,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x50               80                     r11 0x1                1                      ds     0x0                0
  rdx 0x280              640                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x140              320                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4b4     <main.main_Next+48>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x50`. `rip` was `0x55555555e4af` and is now `0x55555555e4b4`. The instruction is 5 bytes long (`b9 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 51, line 78: `mov r8d, GRAY`

*the ground*

```text
(gdb) x/i $rip
=> 0x55555555e4b4 <main.main_Next+48>:    mov    r8d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x50               80                     r11 0x1                1                      ds     0x0                0
  rdx 0x280              640                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x140              320                    r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4ba     <main.main_Next+54>   gs_base 0x0                0
* r8  0xff5a5446         4284109894             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xff5a5446` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff5a5446`. `rip` was `0x55555555e4b4` and is now `0x55555555e4ba`. The instruction is 6 bytes long (`41 b8 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 51, line 79: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x55555555e4ba <main.main_Next+54>:    call   0x5555555a03b0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4bf     <main.main_Next+59>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a00000, 0x0, 0x0, 0x0}, v2_double = {0x43a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43a00000, 0x0}, uint128 = 0x43a00000}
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
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x43a00000, 0x0, 0x0}, v2_double = {0x43a0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xa0, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x43a00000, 0x0, 0x0}, v2_int64 = {0x43a0000000000000, 0x0}, uint128 = 0x43a0000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x43c8, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v8_half = {0x0, 0x43c8, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v4_float = {0x43c80000, 0x42a00000, 0x42a00000, 0x42a00000}, v2_double = {0x42a0000043c80000, 0x42a0000042a00000}, v16_int8 = {0x0, 0x0, 0xc8, 0x43, 0x0, 0x0, 0xa0, 0x42, 0x0, 0x0, 0xa0, 0x42, 0x0, 0x0, 0xa0, 0x42}, v8_int16 = {0x0, 0x43c8, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v4_int32 = {0x43c80000, 0x42a00000, 0x42a00000, 0x42a00000}, v2_int64 = {0x42a0000043c80000, 0x42a0000042a00000}, uint128 = 0x42a0000042a0000042a0000043c80000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x50` and is now `0x0`. `rdx` was `0x280` and is now `0x555557d8e440`. `rsi` was `0x140` and is now `0x555557d8e440`. `rdi` was `0x0` and is now `0x555555651488`. `r8` was `0xff5a5446` and is now `0x555557defd00`. `rip` was `0x55555555e4ba` and is now `0x55555555e4bf`. The instruction is 5 bytes long (`e8 f1 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 51, line 80: `mov edi, 220`

*left edge*

```text
(gdb) x/i $rip
=> 0x55555555e4bf <main.main_Next+59>:    mov    edi,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0xdc               220                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4c4     <main.main_Next+64>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 220 (in hex `0xdc`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55651488`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555651488` and is now `0xdc`. `rip` was `0x55555555e4bf` and is now `0x55555555e4c4`. The instruction is 5 bytes long (`bf dc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 51, line 81: `mov esi, 180`

*top edge*

```text
(gdb) x/i $rip
=> 0x55555555e4c4 <main.main_Next+64>:    mov    esi,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0xdc               220                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4c9     <main.main_Next+69>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 180 (in hex `0xb4`) into `esi`. That fills 4 bytes. Before, `esi` held `0x57d8e440`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xb4`. `rip` was `0x55555555e4c4` and is now `0x55555555e4c9`. The instruction is 5 bytes long (`be b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 51, line 82: `mov edx, 200`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4c9 <main.main_Next+69>:    mov    edx,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xc8               200                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0xdc               220                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4ce     <main.main_Next+74>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 200 (in hex `0xc8`) into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0xc8`. `rip` was `0x55555555e4c9` and is now `0x55555555e4ce`. The instruction is 5 bytes long (`ba c8 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 51, line 83: `mov ecx, 140`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4ce <main.main_Next+74>:    mov    ecx,0x8c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x8c               140                    r11 0x1                1                      ds     0x0                0
  rdx 0xc8               200                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0xdc               220                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4d3     <main.main_Next+79>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 140 (in hex `0x8c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x8c`. `rip` was `0x55555555e4ce` and is now `0x55555555e4d3`. The instruction is 5 bytes long (`b9 8c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 51, line 84: `mov r8d, RED`

*the wall*

```text
(gdb) x/i $rip
=> 0x55555555e4d3 <main.main_Next+79>:    mov    r8d,0xff3c28e6
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x8c               140                    r11 0x1                1                      ds     0x0                0
  rdx 0xc8               200                    r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xb4               180                    r13 0x1                1                      fs     0x0                0
  rdi 0xdc               220                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4d9     <main.main_Next+85>   gs_base 0x0                0
* r8  0xff3c28e6         4282132710             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xff3c28e6` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x57defd00`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff3c28e6`. `rip` was `0x55555555e4d3` and is now `0x55555555e4d9`. The instruction is 6 bytes long (`41 b8 e6 28 3c ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 51, line 85: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x55555555e4d9 <main.main_Next+85>:    call   0x5555555a03b0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4de     <main.main_Next+90>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x435c, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x435c, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x435c0000, 0x43340000, 0x0, 0x0}, v2_double = {0x43340000435c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x43, 0x0, 0x0, 0x34, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x435c, 0x0, 0x4334, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x435c0000, 0x43340000, 0x0, 0x0}, v2_int64 = {0x43340000435c0000, 0x0}, uint128 = 0x43340000435c0000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x43a0, 0x0, 0x430c, 0x0, 0x430c, 0x0, 0x430c}, v8_half = {0x0, 0x43a0, 0x0, 0x430c, 0x0, 0x430c, 0x0, 0x430c}, v4_float = {0x43a00000, 0x430c0000, 0x430c0000, 0x430c0000}, v2_double = {0x430c000043a00000, 0x430c0000430c0000}, v16_int8 = {0x0, 0x0, 0xa0, 0x43, 0x0, 0x0, 0xc, 0x43, 0x0, 0x0, 0xc, 0x43, 0x0, 0x0, 0xc, 0x43}, v8_int16 = {0x0, 0x43a0, 0x0, 0x430c, 0x0, 0x430c, 0x0, 0x430c}, v4_int32 = {0x43a00000, 0x430c0000, 0x430c0000, 0x430c0000}, v2_int64 = {0x430c000043a00000, 0x430c0000430c0000}, uint128 = 0x430c0000430c0000430c000043a00000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x8c` and is now `0x0`. `rdx` was `0xc8` and is now `0x555557d8e440`. `rsi` was `0xb4` and is now `0x555557d8e440`. `rdi` was `0xdc` and is now `0x555555651488`. `r8` was `0xff3c28e6` and is now `0x555557defd00`. `rip` was `0x55555555e4d9` and is now `0x55555555e4de`. The instruction is 5 bytes long (`e8 d2 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 51, line 86: `mov edi, 250`

*left edge*

```text
(gdb) x/i $rip
=> 0x55555555e4de <main.main_Next+90>:    mov    edi,0xfa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0xfa               250                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4e3     <main.main_Next+95>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 250 (in hex `0xfa`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55651488`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555651488` and is now `0xfa`. `rip` was `0x55555555e4de` and is now `0x55555555e4e3`. The instruction is 5 bytes long (`bf fa 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 51, line 87: `mov esi, 240`

*top edge*

```text
(gdb) x/i $rip
=> 0x55555555e4e3 <main.main_Next+95>:    mov    esi,0xf0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0xf0               240                    r13 0x1                1                      fs     0x0                0
  rdi 0xfa               250                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4e8     <main.main_Next+100>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 240 (in hex `0xf0`) into `esi`. That fills 4 bytes. Before, `esi` held `0x57d8e440`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xf0`. `rip` was `0x55555555e4e3` and is now `0x55555555e4e8`. The instruction is 5 bytes long (`be f0 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 51, line 88: `mov edx, 50`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e4e8 <main.main_Next+100>:    mov    edx,0x32
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xf0               240                    r13 0x1                1                      fs     0x0                0
  rdi 0xfa               250                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4ed     <main.main_Next+105>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 50 (in hex `0x32`) into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x32`. `rip` was `0x55555555e4e8` and is now `0x55555555e4ed`. The instruction is 5 bytes long (`ba 32 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 51, line 89: `mov ecx, 80`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e4ed <main.main_Next+105>:    mov    ecx,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x50               80                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xf0               240                    r13 0x1                1                      fs     0x0                0
  rdi 0xfa               250                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4f2     <main.main_Next+110>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x50`. `rip` was `0x55555555e4ed` and is now `0x55555555e4f2`. The instruction is 5 bytes long (`b9 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 51, line 90: `mov r8d, NIGHT`

*the door*

```text
(gdb) x/i $rip
=> 0x55555555e4f2 <main.main_Next+110>:    mov    r8d,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x50               80                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xf0               240                    r13 0x1                1                      fs     0x0                0
  rdi 0xfa               250                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4f8     <main.main_Next+116>   gs_base 0x0                0
* r8  0xff0e0c08         4279110664             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xff0e0c08` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x57defd00`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff0e0c08`. `rip` was `0x55555555e4f2` and is now `0x55555555e4f8`. The instruction is 6 bytes long (`41 b8 08 0c 0e ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 51, line 91: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x55555555e4f8 <main.main_Next+116>:    call   0x5555555a03b0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e4fd     <main.main_Next+121>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43700000, 0x0, 0x0, 0x0}, v2_double = {0x43700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43700000, 0x0, 0x0, 0x0}, v2_int64 = {0x43700000, 0x0}, uint128 = 0x43700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x437a, 0x0, 0x4370, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x437a, 0x0, 0x4370, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x437a0000, 0x43700000, 0x0, 0x0}, v2_double = {0x43700000437a0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7a, 0x43, 0x0, 0x0, 0x70, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x437a, 0x0, 0x4370, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x437a0000, 0x43700000, 0x0, 0x0}, v2_int64 = {0x43700000437a0000, 0x0}, uint128 = 0x43700000437a0000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x43a0, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v8_half = {0x0, 0x43a0, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v4_float = {0x43a00000, 0x42a00000, 0x42a00000, 0x42a00000}, v2_double = {0x42a0000043a00000, 0x42a0000042a00000}, v16_int8 = {0x0, 0x0, 0xa0, 0x43, 0x0, 0x0, 0xa0, 0x42, 0x0, 0x0, 0xa0, 0x42, 0x0, 0x0, 0xa0, 0x42}, v8_int16 = {0x0, 0x43a0, 0x0, 0x42a0, 0x0, 0x42a0, 0x0, 0x42a0}, v4_int32 = {0x43a00000, 0x42a00000, 0x42a00000, 0x42a00000}, v2_int64 = {0x42a0000043a00000, 0x42a0000042a00000}, uint128 = 0x42a0000042a0000042a0000043a00000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x50` and is now `0x0`. `rdx` was `0x32` and is now `0x555557d8e440`. `rsi` was `0xf0` and is now `0x555557d8e440`. `rdi` was `0xfa` and is now `0x555555651488`. `r8` was `0xff0e0c08` and is now `0x555557defd00`. `rip` was `0x55555555e4f8` and is now `0x55555555e4fd`. The instruction is 5 bytes long (`e8 b3 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 51, line 92: `mov edi, 340`

*left edge*

```text
(gdb) x/i $rip
=> 0x55555555e4fd <main.main_Next+121>:    mov    edi,0x154
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x154              340                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e502     <main.main_Next+126>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 340 (in hex `0x154`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55651488`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555651488` and is now `0x154`. `rip` was `0x55555555e4fd` and is now `0x55555555e502`. The instruction is 5 bytes long (`bf 54 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 51, line 93: `mov esi, 210`

*top edge*

```text
(gdb) x/i $rip
=> 0x55555555e502 <main.main_Next+126>:    mov    esi,0xd2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x154              340                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e507     <main.main_Next+131>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 210 (in hex `0xd2`) into `esi`. That fills 4 bytes. Before, `esi` held `0x57d8e440`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0xd2`. `rip` was `0x55555555e502` and is now `0x55555555e507`. The instruction is 5 bytes long (`be d2 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 51, line 94: `mov edx, 50`

*width*

```text
(gdb) x/i $rip
=> 0x55555555e507 <main.main_Next+131>:    mov    edx,0x32
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x154              340                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e50c     <main.main_Next+136>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 50 (in hex `0x32`) into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0x32`. `rip` was `0x55555555e507` and is now `0x55555555e50c`. The instruction is 5 bytes long (`ba 32 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 51, line 95: `mov ecx, 40`

*height*

```text
(gdb) x/i $rip
=> 0x55555555e50c <main.main_Next+136>:    mov    ecx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x154              340                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e511     <main.main_Next+141>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 40 (in hex `0x28`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x28`. `rip` was `0x55555555e50c` and is now `0x55555555e511`. The instruction is 5 bytes long (`b9 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 51, line 96: `mov r8d, GOLD`

*the window*

```text
(gdb) x/i $rip
=> 0x55555555e511 <main.main_Next+141>:    mov    r8d,0xff32befa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x28               40                     r11 0x1                1                      ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x154              340                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e517     <main.main_Next+147>   gs_base 0x0                0
* r8  0xff32befa         4281515770             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xff32befa` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x57defd00`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x555557defd00` and is now `0xff32befa`. `rip` was `0x55555555e511` and is now `0x55555555e517`. The instruction is 6 bytes long (`41 b8 fa be 32 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 51, line 97: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x55555555e517 <main.main_Next+147>:    call   0x5555555a03b0 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e51c     <main.main_Next+152>   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43520000, 0x0, 0x0, 0x0}, v2_double = {0x43520000, 0x0}, v16_int8 = {0x0, 0x0, 0x52, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43520000, 0x0, 0x0, 0x0}, v2_int64 = {0x43520000, 0x0}, uint128 = 0x43520000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x43aa, 0x0, 0x4352, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43aa, 0x0, 0x4352, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43aa0000, 0x43520000, 0x0, 0x0}, v2_double = {0x4352000043aa0000, 0x0}, v16_int8 = {0x0, 0x0, 0xaa, 0x43, 0x0, 0x0, 0x52, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x43aa, 0x0, 0x4352, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43aa0000, 0x43520000, 0x0, 0x0}, v2_int64 = {0x4352000043aa0000, 0x0}, uint128 = 0x4352000043aa0000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x437a, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v8_half = {0x0, 0x437a, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_float = {0x437a0000, 0x42200000, 0x42200000, 0x42200000}, v2_double = {0x42200000437a0000, 0x4220000042200000}, v16_int8 = {0x0, 0x0, 0x7a, 0x43, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42, 0x0, 0x0, 0x20, 0x42}, v8_int16 = {0x0, 0x437a, 0x0, 0x4220, 0x0, 0x4220, 0x0, 0x4220}, v4_int32 = {0x437a0000, 0x42200000, 0x42200000, 0x42200000}, v2_int64 = {0x42200000437a0000, 0x4220000042200000}, uint128 = 0x422000004220000042200000437a0000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x28` and is now `0x0`. `rdx` was `0x32` and is now `0x555557d8e440`. `rsi` was `0xd2` and is now `0x555557d8e440`. `rdi` was `0x154` and is now `0x555555651488`. `r8` was `0xff32befa` and is now `0x555557defd00`. `rip` was `0x55555555e517` and is now `0x55555555e51c`. The instruction is 5 bytes long (`e8 94 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 51, line 98: `mov edi, 540`

*column of the center*

```text
(gdb) x/i $rip
=> 0x55555555e51c <main.main_Next+152>:    mov    edi,0x21c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x21c              540                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e521     <main.main_Next+157>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 540 (in hex `0x21c`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55651488`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555651488` and is now `0x21c`. `rip` was `0x55555555e51c` and is now `0x55555555e521`. The instruction is 5 bytes long (`bf 1c 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 51, line 99: `mov esi, 80`

*row of the center*

```text
(gdb) x/i $rip
=> 0x55555555e521 <main.main_Next+157>:    mov    esi,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x21c              540                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e526     <main.main_Next+162>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `esi`. That fills 4 bytes. Before, `esi` held `0x57d8e440`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555557d8e440` and is now `0x50`. `rip` was `0x55555555e521` and is now `0x55555555e526`. The instruction is 5 bytes long (`be 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 51, line 100: `movss xmm0, [Radius]`

*the first float*

```text
(gdb) x/i $rip
=> 0x55555555e526 <main.main_Next+162>:    movss  xmm0,DWORD PTR [rip+0xe7ae8]        # 0x555555646016
(gdb) x/4xb 0x555555646016
0x555555646016:    0x00    0x00    0x08    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x21c              540                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e52e     <main.main_Next+170>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/4xb 0x555555646016
0x555555646016:    0x00    0x00    0x08    0x42
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42080000, 0x0, 0x0, 0x0}, v2_double = {0x42080000, 0x0}, v16_int8 = {0x0, 0x0, 0x8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42080000, 0x0, 0x0, 0x0}, v2_int64 = {0x42080000, 0x0}, uint128 = 0x42080000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555646016`. That is the place that we call `Radius`. It copies one float, 4 bytes, from the memory at `[Radius]` into `xmm0`. The number is 34. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x55555555e526` and is now `0x55555555e52e`. The instruction is 8 bytes long (`f3 0f 10 05 e8 7a 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555646016` (`Radius`): `00 00 08 42`. The lowest byte stands first. Reading does not change them. As a float that is 34.

#### Step 41 of 51, line 101: `mov edx, WHITE`

*the third whole number*

```text
(gdb) x/i $rip
=> 0x55555555e52e <main.main_Next+170>:    mov    edx,0xffeef0eb
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0xffeef0eb         4293849323             r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x50               80                     r13 0x1                1                      fs     0x0                0
  rdi 0x21c              540                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e533     <main.main_Next+175>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It puts the number `0xffeef0eb` into `edx`. That fills 4 bytes. Before, `edx` held `0x57d8e440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555557d8e440` and is now `0xffeef0eb`. `rip` was `0x55555555e52e` and is now `0x55555555e533`. The instruction is 5 bytes long (`ba eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 51, line 102: `call DrawCircle wrt ..plt`

*draw the moon*

```text
(gdb) x/i $rip
=> 0x55555555e533 <main.main_Next+175>:    call   0x5555555a3bc0 <DrawCircle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe650     140737488348752        ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x1                1                      fs     0x0                0
* rdi 0x555555651488     93824993268872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e538     <main.main_Next+180>   gs_base 0x0                0
  r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4288be1c, 0x0, 0x0, 0x0}, v2_double = {0x4288be1c, 0x0}, v16_int8 = {0x1c, 0xbe, 0x88, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4288be1c, 0x0, 0x0, 0x0}, v2_int64 = {0x4288be1c, 0x0}, uint128 = 0x4288be1c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43b40000, 0x0, 0x0, 0x0}, v2_double = {0x43b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x43b40000, 0x0}, uint128 = 0x43b40000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xa919, 0x643, 0xcea, 0x3fee, 0xfd3a, 0x9ea5, 0x315f, 0x3fbf}, v8_half = {0xa919, 0x643, 0xcea, 0x3fee, 0xfd3a, 0x9ea5, 0x315f, 0x3fbf}, v4_float = {0x643a919, 0x3fee0cea, 0x9ea5fd3a, 0x3fbf315f}, v2_double = {0x3fee0cea0643a919, 0x3fbf315f9ea5fd3a}, v16_int8 = {0x19, 0xa9, 0x43, 0x6, 0xea, 0xc, 0xee, 0x3f, 0x3a, 0xfd, 0xa5, 0x9e, 0x5f, 0x31, 0xbf, 0x3f}, v8_int16 = {0xa919, 0x643, 0xcea, 0x3fee, 0xfd3a, 0x9ea5, 0x315f, 0x3fbf}, v4_int32 = {0x643a919, 0x3fee0cea, 0x9ea5fd3a, 0x3fbf315f}, v2_int64 = {0x3fee0cea0643a919, 0x3fbf315f9ea5fd3a}, uint128 = 0x3fbf315f9ea5fd3a3fee0cea0643a919}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xe44e, 0x40bd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe44e, 0x40bd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40bde44e, 0x0, 0x0, 0x0}, v2_double = {0x40bde44e, 0x0}, v16_int8 = {0x4e, 0xe4, 0xbd, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe44e, 0x40bd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40bde44e, 0x0, 0x0, 0x0}, v2_int64 = {0x40bde44e, 0x0}, uint128 = 0x40bde44e}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ff00000, 0x0, 0x0}, v2_double = {0x3ff0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ff00000, 0x0, 0x0}, v2_int64 = {0x3ff0000000000000, 0x0}, uint128 = 0x3ff0000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x98ac, 0x41ff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x98ac, 0x41ff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41ff98ac, 0x0, 0x0, 0x0}, v2_double = {0x41ff98ac, 0x0}, v16_int8 = {0xac, 0x98, 0xff, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x98ac, 0x41ff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41ff98ac, 0x0, 0x0, 0x0}, v2_int64 = {0x41ff98ac, 0x0}, uint128 = 0x41ff98ac}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** It calls a function that we did not write: `DrawCircle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0xffeef0eb` and is now `0x555557d8e440`. `rsi` was `0x50` and is now `0x555557d8e440`. `rdi` was `0x21c` and is now `0x555555651488`. `rip` was `0x55555555e533` and is now `0x55555555e538`. The instruction is 5 bytes long (`e8 88 56 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 51, line 103: `call EndDrawing wrt ..plt`

*show the picture*

```text
(gdb) x/i $rip
=> 0x55555555e538 <main.main_Next+180>:    call   0x55555555e5cb <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x17329            95017                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e53d     <main.main_Next+185>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x861a, 0x1685, 0xffb6, 0x3ff2, 0x7fb3, 0xb182, 0x7fdc, 0x3ff6}, v8_half = {0x861a, 0x1685, 0xffb6, 0x3ff2, 0x7fb3, 0xb182, 0x7fdc, 0x3ff6}, v4_float = {0x1685861a, 0x3ff2ffb6, 0xb1827fb3, 0x3ff67fdc}, v2_double = {0x3ff2ffb61685861a, 0x3ff67fdcb1827fb3}, v16_int8 = {0x1a, 0x86, 0x85, 0x16, 0xb6, 0xff, 0xf2, 0x3f, 0xb3, 0x7f, 0x82, 0xb1, 0xdc, 0x7f, 0xf6, 0x3f}, v8_int16 = {0x861a, 0x1685, 0xffb6, 0x3ff2, 0x7fb3, 0xb182, 0x7fdc, 0x3ff6}, v4_int32 = {0x1685861a, 0x3ff2ffb6, 0xb1827fb3, 0x3ff67fdc}, v2_int64 = {0x3ff2ffb61685861a, 0x3ff67fdcb1827fb3}, uint128 = 0x3ff67fdcb1827fb33ff2ffb61685861a}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x7fb3, 0xb182, 0x7fdc, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7fb3, 0xb182, 0x7fdc, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xb1827fb3, 0x3ff67fdc, 0x0, 0x0}, v2_double = {0x3ff67fdcb1827fb3, 0x0}, v16_int8 = {0xb3, 0x7f, 0x82, 0xb1, 0xdc, 0x7f, 0xf6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7fb3, 0xb182, 0x7fdc, 0x3ff6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xb1827fb3, 0x3ff67fdc, 0x0, 0x0}, v2_int64 = {0x3ff67fdcb1827fb3, 0x0}, uint128 = 0x3ff67fdcb1827fb3}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4346, 0x3460, 0x4604, 0x6043, 0x434, 0x1b46, 0xa380, 0x6069}, v8_half = {0x4346, 0x3460, 0x4604, 0x6043, 0x434, 0x1b46, 0xa380, 0x6069}, v4_float = {0x34604346, 0x60434604, 0x1b460434, 0x6069a380}, v2_double = {0x6043460434604346, 0x6069a3801b460434}, v16_int8 = {0x46, 0x43, 0x60, 0x34, 0x4, 0x46, 0x43, 0x60, 0x34, 0x4, 0x46, 0x1b, 0x80, 0xa3, 0x69, 0x60}, v8_int16 = {0x4346, 0x3460, 0x4604, 0x6043, 0x434, 0x1b46, 0xa380, 0x6069}, v4_int32 = {0x34604346, 0x60434604, 0x1b460434, 0x6069a380}, v2_int64 = {0x6043460434604346, 0x6069a3801b460434}, uint128 = 0x6069a3801b4604346043460434604346}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4604, 0x6043, 0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181}, v8_half = {0x4604, 0x6043, 0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181}, v4_float = {0x60434604, 0xe8c08738, 0xfa68e008, 0xd1810d1e}, v2_double = {0xe8c0873860434604, 0xd1810d1efa68e008}, v16_int8 = {0x4, 0x46, 0x43, 0x60, 0x38, 0x87, 0xc0, 0xe8, 0x8, 0xe0, 0x68, 0xfa, 0x1e, 0xd, 0x81, 0xd1}, v8_int16 = {0x4604, 0x6043, 0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181}, v4_int32 = {0x60434604, 0xe8c08738, 0xfa68e008, 0xd1810d1e}, v2_int64 = {0xe8c0873860434604, 0xd1810d1efa68e008}, uint128 = 0xd1810d1efa68e008e8c0873860434604}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181, 0x1810, 0x810d}, v8_half = {0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181, 0x1810, 0x810d}, v4_float = {0xe8c08738, 0xfa68e008, 0xd1810d1e, 0x810d1810}, v2_double = {0xfa68e008e8c08738, 0x810d1810d1810d1e}, v16_int8 = {0x38, 0x87, 0xc0, 0xe8, 0x8, 0xe0, 0x68, 0xfa, 0x1e, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81}, v8_int16 = {0x8738, 0xe8c0, 0xe008, 0xfa68, 0xd1e, 0xd181, 0x1810, 0x810d}, v4_int32 = {0xe8c08738, 0xfa68e008, 0xd1810d1e, 0x810d1810}, v2_int64 = {0xfa68e008e8c08738, 0x810d1810d1810d1e}, uint128 = 0x810d1810d1810d1efa68e008e8c08738}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x5f00, 0xfff4, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x5f00, 0xfff4, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xfff45f00, 0x0}, v2_double = {0x0, 0xfff45f00}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5f, 0xf4, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x5f00, 0xfff4, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xfff45f00, 0x0}, v2_int64 = {0x0, 0xfff45f00}, uint128 = 0xfff45f000000000000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xfbe1, 0x70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfbe1, 0x70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x70fbe1, 0x0, 0x0, 0x0}, v2_double = {0x70fbe1, 0x0}, v16_int8 = {0xe1, 0xfb, 0x70, 0x0 <repeats 13 times>}, v8_int16 = {0xfbe1, 0x70, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x70fbe1, 0x0, 0x0, 0x0}, v2_int64 = {0x70fbe1, 0x0}, uint128 = 0x70fbe1}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x3b18, 0xcd1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3b18, 0xcd1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd13b18, 0x0, 0x0, 0x0}, v2_double = {0xcd13b18, 0x0}, v16_int8 = {0x18, 0x3b, 0xd1, 0xc, 0x0 <repeats 12 times>}, v8_int16 = {0x3b18, 0xcd1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd13b18, 0x0, 0x0, 0x0}, v2_int64 = {0xcd13b18, 0x0}, uint128 = 0xcd13b18}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3b73, 0x2}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3b73, 0x2}, v4_float = {0x0, 0x0, 0x0, 0x23b73}, v2_double = {0x0, 0x23b7300000000}, v16_int8 = {0x0 <repeats 12 times>, 0x73, 0x3b, 0x2, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3b73, 0x2}, v4_int32 = {0x0, 0x0, 0x0, 0x23b73}, v2_int64 = {0x0, 0x23b7300000000}, uint128 = 0x23b73000000000000000000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x17329`. `rdx` was `0x555557d8e440` and is now `0x1`. `rsi` was `0x555557d8e440` and is now `0x0`. `rdi` was `0x555555651488` and is now `0x555555724de0`. `r8` was `0x555557defd00` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe650` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x55555555e538` and is now `0x55555555e53d`. The instruction is 5 bytes long (`e8 8e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 51, line 104: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x55555555e53d <main.main_Next+185>:    jmp    0x55555555e484 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x17329            95017                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e484     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555e53d` and is now `0x55555555e484`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 51, line 68: `call WindowShouldClose wrt ..plt`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x55555555e484 <main.main_Next>:    call   0x55555555e5b7 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x17329            95017                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e489     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x2`. `rip` was `0x55555555e484` and is now `0x55555555e489`. The instruction is 5 bytes long (`e8 2e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 51, line 69: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e489 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17329            95017                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e48b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e489` and is now `0x55555555e48b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 51, line 70: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e48b <main.main_Next+7>:    jne    0x55555555e542 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x17329            95017                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555724de0     93824994135520         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e542     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555e48b` and is now `0x55555555e542`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 51, line 106: `call CloseWindow wrt ..plt`

*close the window*

```text
(gdb) x/i $rip
=> 0x55555555e542 <main.main_Close>:    call   0x55555557f990 <CloseWindow>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555e547
(gdb) continue
[LWP 95037 exited]
[LWP 95036 exited]
[LWP 95034 exited]
[LWP 95035 exited]
[LWP 95033 exited]
[LWP 95032 exited]
[LWP 95031 exited]
[LWP 95029 exited]
[LWP 95038 exited]
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555674040     93824993411136         r12 0x7fffffffe958     140737488349528        es     0x0                0
* rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e547     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe60c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe60c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe60c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe60c, 0x0}, v16_int8 = {0xc, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe60c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe60c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe60c, 0x0}, uint128 = 0x7fffffffe60c}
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
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x17329` and is now `0x2`. `rdx` was `0x1` and is now `0x555555674040`. `rsi` was `0x0` and is now `0x555555602922`. `rdi` was `0x555555724de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x55555555e542` and is now `0x55555555e547`. The instruction is 5 bytes long (`e8 49 14 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 51, line 108: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555e547 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x55555555e549     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e547` and is now `0x55555555e549`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 51, line 109: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555e549 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555e54d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe958    0x00000001ffffe968
0x7fffffffe848:    0x000055555555e460    0x00007fffffffe880
0x7fffffffe858:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** `rsp` held `0x7fffffffe820`. The processor calculates 0x7fffffffe820 + 8 = 0x7fffffffe828 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe820` and is now `0x7fffffffe828`. `rip` was `0x55555555e549` and is now `0x55555555e54d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 51, line 110: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555e54d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555674040     93824993411136         r12 0x7fffffffe958     140737488349528        es     0x0                0
  rsi 0x555555602922     93824992946466         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8d0     0x7fffffffe8d0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe958
0x7fffffffe840:    0x00000001ffffe968    0x000055555555e460
0x7fffffffe850:    0x00007fffffffe880    0x00007ffff7ab3eff
0x7fffffffe860:    0x0000000000000000    0x1343d0fe258d3f0f
(gdb) x/10xb 0x555555646010
0x555555646010:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x555555646018:    0x08    0x42
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x55555555e54d` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Mixes colors out of red, green and blue.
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
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Colors", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one column of one band.
;
; @details It uses the registers of main and goes to the next band.
;
; @param   ebx  brightness
; @param   r12d  color
; @param   r13d  number of the band
; @retval  r13d  number of the next band
;
Draw_Band:
.Draw_Band_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       edi, [rbx+rbx+64]                                   ; every column has 2 pixels
  imul      esi, r13d, 80                                       ; every band has 80 pixels
  add       esi, 45                                             ; the first one begins here
  mov       edx, 2                                              ; load the width
  mov       ecx, 70                                             ; load the height
  or        r12d, 0xFF000000                                    ; not transparent
  mov       r8d, r12d                                           ; load the color
  call      DrawRectangle wrt ..plt                             ; draw the column
  inc       r13d                                                ; go to the next band
.Draw_Band_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws 256 columns, from black to a color.
;
; @details Four bands: red, green, blue and all three together.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       edi, WIDTH                                          ; load the width
  mov       esi, HEIGHT                                         ; load the height
  lea       rdx, [Title]                                        ; load address of the title
  call      InitWindow wrt ..plt                                ; open the window
  mov       edi, 60                                             ; 60 pictures per second
  call      SetTargetFPS wrt ..plt                              ; wait after each picture
  xor       r13d, r13d                                          ; begin with band 0
.main_Next:
  call      WindowShouldClose wrt ..plt                         ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing wrt ..plt                              ; begin a new picture
  mov       edi, NIGHT                                          ; load the color
  call      ClearBackground wrt ..plt                           ; fill the window
  xor       ebx, ebx                                            ; begin with brightness 0
.main_Column:
  mov       r12d, ebx                                           ; red is the lowest byte
  call      Draw_Band                                           ; band 0
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 8                                             ; green is byte 1
  call      Draw_Band                                           ; band 1
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 16                                            ; blue is byte 2
  call      Draw_Band                                           ; band 2
  imul      r12d, ebx, 0x010101                                 ; the same in all three bytes
  call      Draw_Band                                           ; band 3
  xor       r13d, r13d                                          ; back to the first band
  inc       ebx                                                 ; a little brighter
  cmp       ebx, 256                                            ; compare with the count
  jl        .main_Column                                        ; repeat for all
  call      EndDrawing wrt ..plt                                ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow wrt ..plt                               ; close the window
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
| 14       | `extern BeginDrawing`                                     | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`                                  | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`                                      | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`                                       | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`                                       | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`                                     | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`                                | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`                                           | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`                                          | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`                                    | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 35       | `db "Colors", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Draw_Band:`                                              | The function `Draw_Band` begins here. What it does: Draws one column of one band. |
| 54       | `.Draw_Band_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Band_Push_Registers`. |
| 55       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `lea edi, [rbx+rbx+64]`                                   | It works out the address in `rbx` plus `rbx` plus 64 and puts this address into `edi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `imul esi, r13d, 80`                                      | It multiplies the number in `r13d` by 80 and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 58       | `add esi, 45`                                             | It adds the number 45 to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `mov edx, 2`                                              | It puts the number 2 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `mov ecx, 70`                                             | It puts the number 70 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `or r12d, 0xFF000000`                                     | It sets every bit of `r12d` to 1 where the number `0xFF000000` (4278190080) has a 1, and leaves the others alone. Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 62       | `mov r8d, r12d`                                           | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 63       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 64       | `inc r13d`                                                | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 65       | `.Draw_Band_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Band_Pop_Registers`. |
| 66       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 67       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `main:`                                                   | The function `main` begins here. What it does: Draws 256 columns, from black to a color. |
| 78       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 79       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `mov edi, WIDTH`                                          | It puts the number `WIDTH` (that is 640) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 83       | `mov esi, HEIGHT`                                         | It puts the number `HEIGHT` (that is 400) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 84       | `lea rdx, [Title]`                                        | It works out the address of `Title` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call InitWindow wrt ..plt`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. The words `wrt ..plt` let the linker find it in a library. |
| 86       | `mov edi, 60`                                             | It puts the number 60 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 87       | `call SetTargetFPS wrt ..plt`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. The words `wrt ..plt` let the linker find it in a library. |
| 88       | `xor r13d, r13d`                                          | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 89       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 90       | `call WindowShouldClose wrt ..plt`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 92       | `jnz .main_Close`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 93       | `call BeginDrawing wrt ..plt`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. The words `wrt ..plt` let the linker find it in a library. |
| 94       | `mov edi, NIGHT`                                          | It puts the number `NIGHT` (that is 0xFF0E0C08) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 95       | `call ClearBackground wrt ..plt`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. The words `wrt ..plt` let the linker find it in a library. |
| 96       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 97       | `.main_Column:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 98       | `mov r12d, ebx`                                           | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 99       | `call Draw_Band`                                          | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 100      | `mov r12d, ebx`                                           | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 101      | `shl r12d, 8`                                             | It moves all bits of `r12d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r12d` sets the upper half of `r12` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 102      | `call Draw_Band`                                          | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 103      | `mov r12d, ebx`                                           | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 104      | `shl r12d, 16`                                            | It moves all bits of `r12d` 16 places to the left. Zeros come in at the right. That is the same as multiplying by 65536. Writing to `r12d` sets the upper half of `r12` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 105      | `call Draw_Band`                                          | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 106      | `imul r12d, ebx, 0x010101`                                | It multiplies the number in `ebx` by `0x010101` (65793) and puts the product into `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. CF and OF become 1 if the product does not fit. |
| 107      | `call Draw_Band`                                          | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 108      | `xor r13d, r13d`                                          | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 109      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 110      | `cmp ebx, 256`                                            | It compares the number in `ebx` (4 bytes) with the number 256. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 111      | `jl .main_Column`                                         | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 112      | `call EndDrawing wrt ..plt`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. The words `wrt ..plt` let the linker find it in a library. |
| 113      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 114      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 115      | `call CloseWindow wrt ..plt`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. The words `wrt ..plt` let the linker find it in a library. |
| 116      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 117      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 118      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 119      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 120      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 121      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 127      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK066
$ nasm -f elf64 colors.asm
$ gcc colors.o -o colors -L../lib -lraylib -lGL -lX11 -lm
$ gdb -q ./colors
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555e490 in main ()
(gdb) x/i $rip
=> 0x55555555e490 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 66 colors
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 152, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e490 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x55555555e491     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe818` becomes `0x7fffffffe810`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe818` and is now `0x7fffffffe810`. `rip` was `0x55555555e490` and is now `0x55555555e491`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe810`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 152, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e491 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe808     0x7fffffffe808       * rip    0x55555555e493     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x000055555555e490    0x00007fffffffe870
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe810` becomes `0x7fffffffe808`. Then the number `0x7fffffffe948` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe810` and is now `0x7fffffffe808`. `rip` was `0x55555555e491` and is now `0x55555555e493`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe808`, holds `48 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe948`.

#### Step 3 of 152, line 81: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555e493 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e495     <main+5>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe808` becomes `0x7fffffffe800`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe800`. `rip` was `0x55555555e493` and is now `0x55555555e495`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe800`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 152, line 82: `mov edi, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e495 <main+5>:    mov    edi,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
* rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e49a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x280`. `rip` was `0x55555555e495` and is now `0x55555555e49a`. The instruction is 5 bytes long (`bf 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 152, line 83: `mov esi, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e49a <main+10>:    mov    esi,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e49f     <main+15>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe948` (with a sign that is -5816). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe948` and is now `0x190`. `rip` was `0x55555555e49a` and is now `0x55555555e49f`. The instruction is 5 bytes long (`be 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 152, line 84: `lea rdx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x55555555e49f <main+15>:    lea    rdx,[rip+0xe7b6a]        # 0x555555646010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555645098     93824993218712         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
* rdx 0x555555646010     93824993222672         r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x280              640                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4a6     <main+22>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555646010` goes into `rdx`. This is the address of `Title`.
- **Registers:**  `rdx` was `0x7fffffffe958` and is now `0x555555646010`. `rip` was `0x55555555e49f` and is now `0x55555555e4a6`. The instruction is 7 bytes long (`48 8d 15 6a 7b 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 152, line 85: `call InitWindow wrt ..plt`

*open the window*

```text
(gdb) x/i $rip
=> 0x55555555e4a6 <main+22>:    call   0x55555555e520 <InitWindow>
(gdb) nexti
[New LWP 95039]
[New LWP 95041]
[New LWP 95042]
[New LWP 95043]
[New LWP 95044]
[New LWP 95045]
[New LWP 95046]
[New LWP 95047]
[New LWP 95048]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x78dde6e5fd29f055 8709371129873690709    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4ab     <main+27>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `InitWindow wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x555555645098` and is now `0xe3830d20`. `rdx` was `0x555555646010` and is now `0x71c18690`. `rsi` was `0x190` and is now `0xbeeb8da01859f727`. `rdi` was `0x280` and is now `0x78dde6e5fd29f055`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x55555555e4a6` and is now `0x55555555e4ab`. The instruction is 5 bytes long (`e8 75 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 152, line 86: `mov edi, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x55555555e4ab <main+27>:    mov    edi,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4b0     <main+32>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `edi`. That fills 4 bytes. Before, `edi` held `0xfd29f055`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x55555555e4ab` and is now `0x55555555e4b0`. The instruction is 5 bytes long (`bf 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 152, line 87: `call SetTargetFPS wrt ..plt`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x55555555e4b0 <main+32>:    call   0x55555555e64a <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4b5     <main+37>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x207              [ CF PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x55555555e4b0` and is now `0x55555555e4b5`. The instruction is 5 bytes long (`e8 95 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 152, line 88: `xor r13d, r13d`

*begin with band 0*

```text
(gdb) x/i $rip
=> 0x55555555e4b5 <main+37>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681 * r13 0x0                0                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4b8     <main.main_Next>    gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `1`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x55555555e4b5` and is now `0x55555555e4b8`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 152, line 90: `call WindowShouldClose wrt ..plt`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x55555555e4b8 <main.main_Next>:    call   0x55555555e587 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x0                0                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4bd     <main.main_Next+5>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555e4b8` and is now `0x55555555e4bd`. The instruction is 5 bytes long (`e8 ca 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 152, line 91: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x55555555e4bd <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x0                0                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4bf     <main.main_Next+7>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x55555555e4bd` and is now `0x55555555e4bf`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 152, line 92: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x55555555e4bf <main.main_Next+7>:    jne    0x55555555e512 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x0                0                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4c1     <main.main_Next+9>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555e4bf` and is now `0x55555555e4c1`. The instruction is 2 bytes long (`75 51`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 152, line 93: `call BeginDrawing wrt ..plt`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x55555555e4c1 <main.main_Next+9>:    call   0x555555577a80 <BeginDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4c6     <main.main_Next+14>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xe3830d20` and is now `0x0`. `rdx` was `0x71c18690` and is now `0x5555556514b8`. `rsi` was `0xbeeb8da01859f727` and is now `0x0`. `rdi` was `0x3c` and is now `0x7fffffffe700`. `r8` was `0x910a2dedab16071a` and is now `0x0`. `r9` was `0x94d049bb133111eb` and is now `0x0`. `r10` was `0x1` and is now `0x0`. `r11` was `0x206` and is now `0x0`. `rip` was `0x55555555e4c1` and is now `0x55555555e4c6`. The instruction is 5 bytes long (`e8 ba 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 152, line 94: `mov edi, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e4c6 <main.main_Next+14>:    mov    edi,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x5555556514b8     93824993268920         r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0xff0e0c08         4279110664             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4cb     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `0xff0e0c08` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe700` (with a sign that is -6400). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0xff0e0c08`. `rip` was `0x55555555e4c6` and is now `0x55555555e4cb`. The instruction is 5 bytes long (`bf 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 152, line 95: `call ClearBackground wrt ..plt`

*fill the window*

```text
(gdb) x/i $rip
=> 0x55555555e4cb <main.main_Next+19>:    call   0x555555577a10 <ClearBackground>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d0     <main.main_Next+24>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rdx` was `0x5555556514b8` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0xff0e0c08` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe630`. `r11` was `0x0` and is now `0x1`. `rip` was `0x55555555e4cb` and is now `0x55555555e4d0`. The instruction is 5 bytes long (`e8 40 95 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 152, line 96: `xor ebx, ebx`

*begin with brightness 0*

```text
(gdb) x/i $rip
=> 0x55555555e4d0 <main.main_Next+24>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d2     <main.main_Column>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555e4d0` and is now `0x55555555e4d2`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 152, line 98: `mov r12d, ebx`

*red is the lowest byte*

```text
(gdb) x/i $rip
=> 0x55555555e4d2 <main.main_Column>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x55555555e4d5     <main.main_Column+3>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x000055555555e490
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `0`. Before, `r12d` held `0xffffe948` (with a sign that is -5816). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe948` and is now `0x0`. `rip` was `0x55555555e4d2` and is now `0x55555555e4d5`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 152, line 99: `call Draw_Band`

*band 0*

```text
(gdb) x/i $rip
=> 0x55555555e4d5 <main.main_Column+3>:    call   0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x55555555e460     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x000055555555e4da    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555e4da`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe7f8`. `rip` was `0x55555555e4d5` and is now `0x55555555e460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f8`, holds `da e4 55 55 55 55 00 00`. As a number that is `0x55555555e4da`.

#### Step 20 of 152, line 55: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555e460 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e464     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555e460` and is now `0x55555555e464`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 152, line 56: `lea edi, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e464 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    edi,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x0                0                      fs     0x0                0
* rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e468     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `edi`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x40`. `rip` was `0x55555555e464` and is now `0x55555555e468`. The instruction is 4 bytes long (`8d 7c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 152, line 57: `imul esi, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x55555555e468 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   esi,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46c     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 80 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x55555555e468` and is now `0x55555555e46c`. The instruction is 4 bytes long (`41 6b f5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 152, line 58: `add esi, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x55555555e46c <Draw_Band.Draw_Band_Push_Registers+12>:    add    esi,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e46f     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 45 = 45 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x2d`. `rip` was `0x55555555e46c` and is now `0x55555555e46f`. The instruction is 3 bytes long (`83 c6 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 152, line 59: `mov edx, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555e46f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e474     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x55555555e46f` and is now `0x55555555e474`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 152, line 60: `mov ecx, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x55555555e474 <Draw_Band.Draw_Band_Push_Registers+20>:    mov    ecx,0x46
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0x0                0                      es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e479     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x46`. `rip` was `0x55555555e474` and is now `0x55555555e479`. The instruction is 5 bytes long (`b9 46 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 152, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x55555555e479 <Draw_Band.Draw_Band_Push_Registers+25>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                    * r12 0xff000000         4278190080             es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e480     <Draw_Band.Draw_Ban…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x55555555e479` and is now `0x55555555e480`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 152, line 62: `mov r8d, r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x55555555e480 <Draw_Band.Draw_Band_Push_Registers+32>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
  rcx 0x46               70                     r11 0x1                1                      ds     0x0                0
  rdx 0x2                2                      r12 0xff000000         4278190080             es     0x0                0
  rsi 0x2d               45                     r13 0x0                0                      fs     0x0                0
  rdi 0x40               64                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e483     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xff000000` (with a sign that is -16777216). Before, `r8d` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff000000`. `rip` was `0x55555555e480` and is now `0x55555555e483`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 152, line 63: `call DrawRectangle wrt ..plt`

*draw the column*

```text
(gdb) x/i $rip
=> 0x55555555e483 <Draw_Band.Draw_Band_Push_Registers+35>:    call   0x5555555a0370 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe630     140737488348720        ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555557d8e440     93825034413120         r12 0xff000000         4278190080             es     0x0                0
* rsi 0x555557d8e440     93825034413120         r13 0x0                0                      fs     0x0                0
* rdi 0x555555651468     93824993268840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x555555645098     93824993218712         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x55555555e488     <Draw_Band.Draw_Ban…   gs_base 0x0                0
* r8  0x555557defd00     93825034812672       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8c0    0x000055555555e4da
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
(gdb) x/7xb 0x555555646010
0x555555646010:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x46` and is now `0x0`. `rdx` was `0x2` and is now `0x555557d8e440`. `rsi` was `0x2d` and is now `0x555557d8e440`. `rdi` was `0x40` and is now `0x555555651468`. `r8` was `0xff000000` and is now `0x555557defd00`. `rip` was `0x55555555e483` and is now `0x55555555e488`. The instruction is 5 bytes long (`e8 e8 1e 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 28 of the 152 steps of `colors`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

The other steps follow in [Week 67a](../WEEK067/WEEK067a.md).

---

## More Programs

The extra book [47-window.pdf](../textbook/steps/47-window.pdf) shows the steps of the other programs of this chapter, too: `broken` (28), `fixed` (28), `flag` (40), `hud` (44), `stairs` (119), `target` (84).

[Back to Week 66](WEEK066.md)
