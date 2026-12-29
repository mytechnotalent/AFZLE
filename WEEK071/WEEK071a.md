# Week 71a: Every Line and Every Step in GDB

This is the second notebook of [Week 71](WEEK071.md), *The 3D Engine: The Plan, Many Files and the First Window*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `empty.asm`: the source code

```nasm
;
; FILE: empty.asm
;
; DESCRIPTION:
; The smallest program with our engine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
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
  db        "My engine", 0                                      ; title of the window
Hello:
  db        "Here will be a world", 0                           ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens a window with the engine and writes a line.
;
; @details Four calls are enough for the whole life of a window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       rdi, [Hello]                                        ; load address of the text
  mov       esi, 190                                            ; load X
  mov       edx, 190                                            ; load Y
  mov       ecx, 24                                             ; load the size
  mov       r8d, GREEN                                          ; load the color
  call      DrawText wrt ..plt                                  ; draw the text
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
| 17       | `extern DrawText`                                         | `DrawText` is not in this file. The linker finds it in a library. |
| 18       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 19       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 20       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 22       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 30       | `db "My engine", 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Hello:`                                                  | A name for the memory that follows. In the code, `Hello` is the address of its first byte, and `[Hello]` is what lies there. |
| 32       | `db "Here will be a world", 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                                                   | The function `main` begins here. What it does: Opens a window with the engine and writes a line. |
| 49       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 51       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 53       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 54       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 55       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 56       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 57       | `lea rdi, [Hello]`                                        | It works out the address of `Hello` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov esi, 190`                                            | It puts the number 190 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `mov edx, 190`                                            | It puts the number 190 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `mov ecx, 24`                                             | It puts the number 24 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `mov r8d, GREEN`                                          | It puts the number `GREEN` (that is 0xFF88FF39) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 62       | `call DrawText wrt ..plt`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 64       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 65       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 66       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 67       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 70       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `empty` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK071
$ ../engine/build.sh empty
Built: empty
$ gdb -q ./empty
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 71 empty
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 21, line 50: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9e8     140737488349672        r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe9d8     140737488349656        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `rsp` held `0x7fffffffe8a8`. The processor calculates 0x7fffffffe8a8 − 8 = 0x7fffffffe8a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8a8` and is now `0x7fffffffe8a0`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 21, line 51: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9e8     140737488349672        r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x7fffffffe9d8     140737488349656        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 21, line 52: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564e00 <Open_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562be0
(gdb) continue
[New LWP 96762]
[New LWP 96763]
[New LWP 96764]
[New LWP 96765]
[New LWP 96766]
[New LWP 96767]
[New LWP 96768]
[New LWP 96769]
[New LWP 96770]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be0     <main.main_Next>    gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe9e8` and is now `0x71c18690`. `rsi` was `0x7fffffffe9d8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 20 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 21, line 54: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next>:    call   0x555555564e25 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be5     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x2`. `rdx` was `0x71c18690` and is now `0x0`. `rsi` was `0xbeeb8da01859f727` and is now `0x1`. `rdi` was `0x3c` and is now `0x7fffebd4d3ac`. `r8` was `0x910a2dedab16071a` and is now `0x1`. `r9` was `0x94d049bb133111eb` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe6c0`. `r11` was `0x202` and is now `0x1`. `rip` was `0x555555562be0` and is now `0x555555562be5`. The instruction is 5 bytes long (`e8 40 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 21, line 55: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be7     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be5` and is now `0x555555562be7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 56: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+7>:    je     0x555555562c11 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be9     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be7` and is now `0x555555562be9`. The instruction is 2 bytes long (`74 28`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 57: `lea rdi, [Hello]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main.main_Next+9>:    lea    rdi,[rip+0x17f42a]        # 0x5555556e201a
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf0     <main.main_Next+16>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201a` goes into `rdi`. This is the address of `Hello`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x5555556e201a`. `rip` was `0x555555562be9` and is now `0x555555562bf0`. The instruction is 7 bytes long (`48 8d 3d 2a f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 58: `mov esi, 190`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Next+16>:    mov    esi,0xbe
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bf5     <main.main_Next+21>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 190 (in hex `0xbe`) into `esi`. That fills 4 bytes. Before, `esi` held `1`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0xbe`. `rip` was `0x555555562bf0` and is now `0x555555562bf5`. The instruction is 5 bytes long (`be be 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 59: `mov edx, 190`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main.main_Next+21>:    mov    edx,0xbe
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0xbe               190                    r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bfa     <main.main_Next+26>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 190 (in hex `0xbe`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xbe`. `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`ba be 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 60: `mov ecx, 24`

*load the size*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main.main_Next+26>:    mov    ecx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
* rcx 0x18               24                     r11 0x1                1                      ds     0x0                0
  rdx 0xbe               190                    r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562bff     <main.main_Next+31>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 24 (in hex `0x18`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x18`. `rip` was `0x555555562bfa` and is now `0x555555562bff`. The instruction is 5 bytes long (`b9 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 61: `mov r8d, GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next+31>:    mov    r8d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe6c0     140737488348864        ss     0x2b               43
  rcx 0x18               24                     r11 0x1                1                      ds     0x0                0
  rdx 0xbe               190                    r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c05     <main.main_Next+37>   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number `0xff88ff39` into `r8d`. That fills 4 bytes. Before, `r8d` held `1`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562bff` and is now `0x555555562c05`. The instruction is 6 bytes long (`41 b8 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 62: `call DrawText wrt ..plt`

*draw the text*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Next+37>:    call   0x555555635be0 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x555557971a70     93825030101616         cs     0x33               51
  rbx 0x0                0                    * r10 0xff88ff39         4287168313             ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x55555803d7b0     93825037227952         r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c0a     <main.main_Next+42>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawText wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x18` and is now `0x0`. `rdx` was `0xbe` and is now `0x55555803d7b0`. `rsi` was `0xbe` and is now `0x555558043450`. `rdi` was `0x5555556e201a` and is now `0x555555905e88`. `r8` was `0xff88ff39` and is now `0x5555580a4d10`. `r9` was `0x1` and is now `0x555557971a70`. `r10` was `0x7fffffffe6c0` and is now `0xff88ff39`. `rip` was `0x555555562c05` and is now `0x555555562c0a`. The instruction is 5 bytes long (`e8 d6 2f 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 21, line 63: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+42>:    call   0x555555564e64 <Show_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x179f7            96759                * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c0f     <main.main_Next+47>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x179f7`. `rdx` was `0x55555803d7b0` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555555905e88` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r9` was `0x555557971a70` and is now `0x0`. `r10` was `0xff88ff39` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x555555562c0a` and is now `0x555555562c0f`. The instruction is 5 bytes long (`e8 55 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 21, line 64: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+47>:    jmp    0x555555562be0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x179f7            96759                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be0     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562be0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 54: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562be0 <main.main_Next>:    call   0x555555564e25 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x179f7            96759                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be5     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562be0` and is now `0x555555562be5`. The instruction is 5 bytes long (`e8 40 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 21, line 55: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562be5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x179f7            96759                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562be7     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be5` and is now `0x555555562be7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 56: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+7>:    je     0x555555562c11 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x179f7            96759                  r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c11     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562be7` and is now `0x555555562c11`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 66: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Close>:    call   0x555555564e72 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c16
(gdb) continue
[LWP 96769 exited]
[LWP 96767 exited]
[LWP 96766 exited]
[LWP 96764 exited]
[LWP 96768 exited]
[LWP 96765 exited]
[LWP 96763 exited]
[LWP 96762 exited]
[LWP 96770 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0x7fffffffe9d8     140737488349656        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c16     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x179f7` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c11` and is now `0x555555562c16`. The instruction is 5 bytes long (`e8 5c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 21, line 68: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555562c18     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c16` and is now `0x555555562c18`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 21, line 69: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a8     0x7fffffffe8a8       * rip    0x555555562c1c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8b8:    0x00007fffffffe9d8    0x00000001ffffe9e8
0x7fffffffe8c8:    0x0000555555562bd0    0x00007fffffffe900
0x7fffffffe8d8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `rsp` held `0x7fffffffe8a0`. The processor calculates 0x7fffffffe8a0 + 8 = 0x7fffffffe8a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe8a8`. `rip` was `0x555555562c18` and is now `0x555555562c1c`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 21, line 70: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe9d8     140737488349656        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe950     0x7fffffffe950         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000001    0x00007fffffffe9d8
0x7fffffffe8c0:    0x00000001ffffe9e8    0x0000555555562bd0
0x7fffffffe8d0:    0x00007fffffffe900    0x00007ffff7ab3eff
0x7fffffffe8e0:    0x0000000000000000    0x5b68cbde81d2326f
(gdb) x/31xb 0x5555556e2010
0x5555556e2010:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x5555556e2018:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x5555556e2020:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x5555556e2028:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8a8` and is now `0x7fffffffe8b0`. `rip` was `0x555555562c1c` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8a8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [50-engine.pdf](../textbook/steps/50-engine.pdf) shows the steps of the other programs of this chapter, too: `bars` (62), `broken` (32), `clock` (43), `fixed` (32), `slow` (47).

[Back to Week 71](WEEK071.md)
