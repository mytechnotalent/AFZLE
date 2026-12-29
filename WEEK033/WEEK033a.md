# Week 33a: Every Line and Every Step in GDB

This is the second notebook of [Week 33](WEEK033.md), *The Stack: push and pop, Byte by Byte*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `watch.asm`: the source code

```nasm
;
; FILE: watch.asm
;
; DESCRIPTION:
; Watches rsp while numbers come and go.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "rsp moved by %lld, on top lies %lld", 10, 0        ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how far rsp has moved, and the number on top.
;
; @details It must subtract its own return address and its own space.
;
; @param   rbx  first rsp
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.Show_Calculate:
  lea       rax, [rsp+16]                                       ; where rsp was before the call
  mov       rsi, rbx                                            ; load the first rsp
  sub       rsi, rax                                            ; subtract the new one
  mov       rdx, [rax]                                          ; read what lies on top
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.Show_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Pushes three numbers and takes them off again.
;
; @details rbx keeps the first rsp. r12 is saved only to have 16 bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, rsp                                            ; remember where rsp is now
.main_Push:
  push      11                                                  ; first number
  push      22                                                  ; second number
  call      Show                                                ; show the top
  push      33                                                  ; third number
  push      44                                                  ; fourth number
  call      Show                                                ; show the top
.main_Pop:
  pop       rax                                                 ; take 44 off
  pop       rax                                                 ; take 33 off
  call      Show                                                ; show the top
  pop       rax                                                 ; take 22 off
  pop       rax                                                 ; take 11 off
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "rsp moved by %lld, on top lies %lld", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Show:`                                                   | The function `Show` begins here. What it does: Shows how far rsp has moved, and the number on top. |
| 41       | `.Show_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Push_Registers`. |
| 42       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.Show_Calculate:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Calculate`. |
| 44       | `lea rax, [rsp+16]`                                       | It works out the address in `rsp` plus 16 and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 46       | `sub rsi, rax`                                            | It subtracts the number in `rax` from `rsi` (8 bytes). The difference stays in `rsi`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 47       | `mov rdx, [rax]`                                          | It goes to the memory at the address in `rax`, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 48       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 50       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 51       | `.Show_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pop_Registers`. |
| 52       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 53       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 63       | `main:`                                                   | The function `main` begins here. What it does: Pushes three numbers and takes them off again. |
| 64       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 65       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 66       | `mov rbx, rsp`                                            | It copies the number in `rsp` into `rbx`. `rsp` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 67       | `.main_Push:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push`. |
| 68       | `push 11`                                                 | It puts the number 11 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `push 22`                                                 | It puts the number 22 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 71       | `push 33`                                                 | It puts the number 33 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 72       | `push 44`                                                 | It puts the number 44 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 73       | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 74       | `.main_Pop:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop`. |
| 75       | `pop rax`                                                 | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `pop rax`                                                 | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 77       | `call Show`                                               | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 78       | `pop rax`                                                 | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `pop rax`                                                 | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `watch` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK033
$ nasm -f elf64 watch.asm
$ gcc watch.o -o watch
$ gdb -q ./watch
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555165 in main ()
(gdb) x/i $rip
=> 0x555555555165 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 33 watch
```

#### Step 1 of 46, line 65: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555165 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555165` and is now `0x555555555166`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 46, line 66: `mov rbx, rsp`

*remember where rsp is now*

```text
(gdb) x/i $rip
=> 0x555555555166 <main+1>:    mov    rbx,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main.main_Push>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbx`. The number is `0x7fffffffe9c0`. Before, `rbx` held `0`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7fffffffe9c0`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`48 89 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 46, line 68: `push 11`

*first number*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Push>:    push   0xb
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555516b     <main.main_Push+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555165    0x00007fffffffea30
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number 11 (in hex `0xb`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`6a 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `0b 00 00 00 00 00 00 00`. As a number that is 11 (in hex `0xb`).

#### Step 4 of 46, line 69: `push 22`

*second number*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Push+2>:    push   0x16
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516d     <main.main_Push+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number 22 (in hex `0x16`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555516b` and is now `0x55555555516d`. The instruction is 2 bytes long (`6a 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `16 00 00 00 00 00 00 00`. As a number that is 22 (in hex `0x16`).

#### Step 5 of 46, line 70: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x55555555516d <main.main_Push+4>:    call   0x555555555140 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555172    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555172`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555516d` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `72 51 55 55 55 55 00 00`. As a number that is `0x555555555172`.

#### Step 6 of 46, line 42: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555144     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 46, line 44: `lea rax, [rsp+16]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show.Show_Calculate>:    lea    rax,[rsp+0x10]
(gdb) stepi
(gdb) info registers
* rax 0x7fffffffe9b0     140737488349616        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555149     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds `0x7fffffffe9a0`. The result `0x7fffffffe9b0` goes into `rax`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`48 8d 44 24 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 46, line 45: `mov rsi, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x555555555149 <Show.Show_Calculate+5>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe9c0     140737488349632        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514c     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x7fffffffe9c0`. Before, `rsi` held `0x7fffffffeaf8`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 46, line 46: `sub rsi, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Calculate+8>:    sub    rsi,rax
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514f     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsi` held `0x7fffffffe9c0`. `rax` holds `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe9b0 = 16 and puts the result into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe9c0` and is now `0x10`. `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`48 29 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 46, line 47: `mov rdx, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x55555555514f <Show.Show_Calculate+11>:    mov    rdx,QWORD PTR [rax]
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555152     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7fffffffe9b0`. That is the address: `0x7fffffffe9b0`. It copies 8 bytes from the memory at `[rax]` into `rdx`. The number is 22 (in hex `0x16`). Before, `rdx` held `0x7fffffffeb08`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x16`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`48 8b 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9b0`: `16 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22 (in hex `0x16`).

#### Step 11 of 46, line 48: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555152 <Show.Show_Calculate+14>:    lea    rdi,[rip+0x2eb7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555159     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555152` and is now `0x555555555159`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 46, line 49: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555159 <Show.Show_Calculate+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515b     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffffe9b0` (with a sign that is -5712).
- **Registers:**  `rax` was `0x7fffffffe9b0` and is now `0x0`. `rip` was `0x555555555159` and is now `0x55555555515b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 46, line 50: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show.Show_Calculate+23>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555160
(gdb) continue
(gdb) info registers
* rax 0x20               32                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555160     <Show.Show_Pop_Regi…   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555172
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x16` and is now `0x0`. `rsi` was `0x10` and is now `0x7fffffffe7f0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555515b` and is now `0x555555555160`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 46, line 52: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555164     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555172    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 46, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Push+9>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555172`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555164` and is now `0x555555555172`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `72 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 46, line 71: `push 33`

*third number*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Push+9>:    push   0x21
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555174     <main.main_Push+11>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000021    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number 33 (in hex `0x21`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`6a 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `21 00 00 00 00 00 00 00`. As a number that is 33 (in hex `0x21`).

#### Step 17 of 46, line 72: `push 44`

*fourth number*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Push+11>:    push   0x2c
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <main.main_Push+13>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number 44 (in hex `0x2c`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`6a 2c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `2c 00 00 00 00 00 00 00`. As a number that is 44 (in hex `0x2c`).

#### Step 18 of 46, line 73: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Push+13>:    call   0x555555555140 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555517b    0x000000000000002c
0x7fffffffe9a8:    0x0000000000000021    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555176` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `7b 51 55 55 55 55 00 00`. As a number that is `0x55555555517b`.

#### Step 19 of 46, line 42: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555144     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 46, line 44: `lea rax, [rsp+16]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show.Show_Calculate>:    lea    rax,[rsp+0x10]
(gdb) stepi
(gdb) info registers
* rax 0x7fffffffe9a0     140737488349600        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f0     140737488349168        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555149     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds `0x7fffffffe990`. The result `0x7fffffffe9a0` goes into `rax`.
- **Registers:**  `rax` was `0x20` and is now `0x7fffffffe9a0`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`48 8d 44 24 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 46, line 45: `mov rsi, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x555555555149 <Show.Show_Calculate+5>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9a0     140737488349600        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe9c0     140737488349632        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x7fffffffe9c0`. Before, `rsi` held `0x7fffffffe7f0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe7f0` and is now `0x7fffffffe9c0`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 46, line 46: `sub rsi, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Calculate+8>:    sub    rsi,rax
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9a0     140737488349600        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514f     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsi` held `0x7fffffffe9c0`. `rax` holds `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe9a0 = 32 and puts the result into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe9c0` and is now `0x20`. `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`48 29 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 46, line 47: `mov rdx, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x55555555514f <Show.Show_Calculate+11>:    mov    rdx,QWORD PTR [rax]
(gdb) x/8xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x2c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9a0     140737488349600        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555152     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/8xb 0x7fffffffe9a0
0x7fffffffe9a0:    0x2c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7fffffffe9a0`. That is the address: `0x7fffffffe9a0`. It copies 8 bytes from the memory at `[rax]` into `rdx`. The number is 44 (in hex `0x2c`). Before, `rdx` held `0`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x2c`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`48 8b 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9a0`: `2c 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 44 (in hex `0x2c`).

#### Step 24 of 46, line 48: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555152 <Show.Show_Calculate+14>:    lea    rdi,[rip+0x2eb7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9a0     140737488349600        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555159     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558010`. `rip` was `0x555555555152` and is now `0x555555555159`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 46, line 49: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555159 <Show.Show_Calculate+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2c               44                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x20               32                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515b     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffffe9a0` (with a sign that is -5728).
- **Registers:**  `rax` was `0x7fffffffe9a0` and is now `0x0`. `rip` was `0x555555555159` and is now `0x55555555515b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 46, line 50: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show.Show_Calculate+23>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555160
(gdb) continue
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632      * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555160     <Show.Show_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x00007fffffffea70    0x000055555555517b
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rdx` was `0x2c` and is now `0x0`. `rsi` was `0x20` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x20` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x555555555160`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 46, line 52: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555164     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x000055555555517b    0x000000000000002c
0x7fffffffe9a8:    0x0000000000000021    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 46, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517b     <main.main_Pop>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000000000000021
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555164` and is now `0x55555555517b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `7b 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 46, line 75: `pop rax`

*take 44 off*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Pop>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555517c     <main.main_Pop+1>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000000000000021    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 44 (in hex `0x2c`). Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rax` was `0x20` and is now `0x2c`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517b` and is now `0x55555555517c`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `2c 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 46, line 76: `pop rax`

*take 33 off*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Pop+1>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x21               33                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main.main_Pop+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 33 (in hex `0x21`). Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rax` was `0x2c` and is now `0x21`. `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555517c` and is now `0x55555555517d`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `21 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 46, line 77: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Pop+2>:    call   0x555555555140 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x21               33                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Show.Show_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555182    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555182`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517d` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `82 51 55 55 55 55 00 00`. As a number that is `0x555555555182`.

#### Step 32 of 46, line 42: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Show.Show_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x21               33                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555144     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 46, line 44: `lea rax, [rsp+16]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x555555555144 <Show.Show_Calculate>:    lea    rax,[rsp+0x10]
(gdb) stepi
(gdb) info registers
* rax 0x7fffffffe9b0     140737488349616        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555149     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds `0x7fffffffe9a0`. The result `0x7fffffffe9b0` goes into `rax`.
- **Registers:**  `rax` was `0x21` and is now `0x7fffffffe9b0`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`48 8d 44 24 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 46, line 45: `mov rsi, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x555555555149 <Show.Show_Calculate+5>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe9c0     140737488349632        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514c     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x7fffffffe9c0`. Before, `rsi` held `0x7fffffffe7e1`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe7e1` and is now `0x7fffffffe9c0`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 46, line 46: `sub rsi, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x55555555514c <Show.Show_Calculate+8>:    sub    rsi,rax
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514f     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsi` held `0x7fffffffe9c0`. `rax` holds `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9c0 − 0x7fffffffe9b0 = 16 and puts the result into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe9c0` and is now `0x10`. `rip` was `0x55555555514c` and is now `0x55555555514f`. The instruction is 3 bytes long (`48 29 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 46, line 47: `mov rdx, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x55555555514f <Show.Show_Calculate+11>:    mov    rdx,QWORD PTR [rax]
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555152     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x7fffffffe9b0
0x7fffffffe9b0:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7fffffffe9b0`. That is the address: `0x7fffffffe9b0`. It copies 8 bytes from the memory at `[rax]` into `rdx`. The number is 22 (in hex `0x16`). Before, `rdx` held `0`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x16`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`48 8b 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9b0`: `16 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22 (in hex `0x16`).

#### Step 37 of 46, line 48: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555152 <Show.Show_Calculate+14>:    lea    rdi,[rip+0x2eb7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7fffffffe9b0     140737488349616        r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555159     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558010`. `rip` was `0x555555555152` and is now `0x555555555159`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 46, line 49: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555159 <Show.Show_Calculate+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x16               22                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515b     <Show.Show_Calculat…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffffe9b0` (with a sign that is -5712).
- **Registers:**  `rax` was `0x7fffffffe9b0` and is now `0x0`. `rip` was `0x555555555159` and is now `0x55555555515b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 46, line 50: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show.Show_Calculate+23>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555160
(gdb) continue
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555160     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x000000000000002c    0x0000555555555182
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rdx` was `0x16` and is now `0x0`. `rsi` was `0x10` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558010` and is now `0x7fffffffe7c0`. `rip` was `0x55555555515b` and is now `0x555555555160`. The instruction is 5 bytes long (`e8 d0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 46, line 52: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <Show.Show_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555164     <Show.Show_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555182    0x0000000000000016
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 41 of 46, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555182     <main.main_Pop+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000016    0x000000000000000b
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555182`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555164` and is now `0x555555555182`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `82 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 46, line 78: `pop rax`

*take 22 off*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Pop+7>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555183     <main.main_Pop+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000000000000000b    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555165    0x00007fffffffea30
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 22 (in hex `0x16`). Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rax` was `0x20` and is now `0x16`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555182` and is now `0x555555555183`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `16 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 46, line 79: `pop rax`

*take 11 off*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Pop+8>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 11 (in hex `0xb`). Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rax` was `0x16` and is now `0xb`. `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555183` and is now `0x555555555184`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `0b 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 46, line 81: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffffffe9c0     140737488349632        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 46, line 82: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555187     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555165    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x7fffffffe9c0` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555186` and is now `0x555555555187`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 46, line 83: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555165
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x2ce46ea050d9a4ea
(gdb) x/37xb 0x555555558010
0x555555558010:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x555555558018:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x555555558020:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x555555558028:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x555555558030:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555187` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `gaps.asm`: the source code

```nasm
;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number safe on the stack.
;
; @details The calculation needs eax, but its number is needed later.
;
; @param   None
; @retval  eax  the number 50
;
main:
.main_Start:
  mov       eax, 8                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       eax, 6                                              ; load another number
  imul      eax, eax, 7                                         ; calculate with it
  pop       rcx                                                 ; get the first number back
  add       eax, ecx                                            ; add it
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
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                                                   | The function `main` begins here. What it does: Keeps a number safe on the stack. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 8`                                              | It puts the number 8 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `push rax`                                                | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 32       | `mov eax, 6`                                              | It puts the number 6 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `imul eax, eax, 7`                                        | It multiplies the number in `eax` by 7 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 34       | `pop rcx`                                                 | It takes the top number from the stack and puts it into `rcx`, then `rsp` becomes 8 larger. No flag changes. |
| 35       | `add eax, ecx`                                            | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 36       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 42       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `gaps` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK033
$ nasm -f elf64 gaps.asm
$ gcc gaps.o -o gaps
$ gdb -q ./gaps
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 33 gaps
```

#### Step 1 of 7, line 30: `mov eax, 8`

*load a number*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x8
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9d8     0x7fffffffe9d8       * rip    0x555555555135     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
0x7fffffffea08:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number `8` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x8`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 08 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 7, line 31: `push rax`

*keep it safe*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x555555555136     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x0000000000000008    0x00007ffff7c2a601
0x7fffffffe9e0:    0x00007fffffffeac0    0x00007fffffffeb08
0x7fffffffe9f0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffea00:    0x00007fffffffea40    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9d8` becomes `0x7fffffffe9d0`. Then the number `8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9d8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555135` and is now `0x555555555136`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9d0`, holds `08 00 00 00 00 00 00 00`. As a number that is `8`.

#### Step 3 of 7, line 32: `mov eax, 6`

*load another number*

```text
(gdb) x/i $rip
=> 0x555555555136 <main+6>:    mov    eax,0x6
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x55555555513b     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x0000000000000008    0x00007ffff7c2a601
0x7fffffffe9e0:    0x00007fffffffeac0    0x00007fffffffeb08
0x7fffffffe9f0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffea00:    0x00007fffffffea40    0x00007ffff7fe2d46
```

- **What:** It puts the number `6` into `eax`. That fills 4 bytes. Before, `eax` held `8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x8` and is now `0x6`. `rip` was `0x555555555136` and is now `0x55555555513b`. The instruction is 5 bytes long (`b8 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 7, line 33: `imul eax, eax, 7`

*calculate with it*

```text
(gdb) x/i $rip
=> 0x55555555513b <main+11>:    imul   eax,eax,0x7
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x55555555513e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x0000000000000008    0x00007ffff7c2a601
0x7fffffffe9e0:    0x00007fffffffeac0    0x00007fffffffeb08
0x7fffffffe9f0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffea00:    0x00007fffffffea40    0x00007ffff7fe2d46
```

- **What:** It multiplies with a sign: 6 × 7 = 42. The result goes into `eax`.
- **Registers:**  `rax` was `0x6` and is now `0x2a`. `rip` was `0x55555555513b` and is now `0x55555555513e`. The instruction is 3 bytes long (`6b c0 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 7, line 34: `pop rcx`

*get the first number back*

```text
(gdb) x/i $rip
=> 0x55555555513e <main+14>:    pop    rcx
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d8     0x7fffffffe9d8       * rip    0x55555555513f     <main+15>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
0x7fffffffea08:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rcx`: `8`. Then `rsp` becomes 8 larger: `0x7fffffffe9d0` becomes `0x7fffffffe9d8`.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x8`. `rsp` was `0x7fffffffe9d0` and is now `0x7fffffffe9d8`. `rip` was `0x55555555513e` and is now `0x55555555513f`. The instruction is 1 byte long (`59`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9d0`. There stood `08 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 6 of 7, line 35: `add eax, ecx`

*add it*

```text
(gdb) x/i $rip
=> 0x55555555513f <main+15>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9d8     0x7fffffffe9d8       * rip    0x555555555141     <main+17>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
0x7fffffffea08:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `eax` held 42 (in hex `0x2a`). `ecx` holds `8`. The processor calculates 42 + 8 = 50 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2a` and is now `0x32`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 7, line 36: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+17>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9e0     0x7fffffffe9e0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9e0:    0x00007fffffffeac0    0x00007fffffffeb08
0x7fffffffe9f0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffea00:    0x00007fffffffea40    0x00007ffff7fe2d46
0x7fffffffea10:    0x0000000000000000    0xcf7c29d36772b684
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9d8` and is now `0x7fffffffe9e0`. `rip` was `0x555555555141` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9d8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `room.asm`: the source code

```nasm
;
; FILE: room.asm
;
; DESCRIPTION:
; Uses room on the stack without push.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps two numbers on the stack and adds them.
;
; @details sub makes the room, add gives it back.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  sub       rsp, 16                                             ; make room for 16 bytes
  mov       dword [rsp], 30                                     ; store the first number
  mov       dword [rsp+4], 12                                   ; store the second number
  mov       eax, [rsp]                                          ; load the first number
  add       eax, [rsp+4]                                        ; add the second number
  add       rsp, 16                                             ; give the room back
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
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                                                   | The function `main` begins here. What it does: Keeps two numbers on the stack and adds them. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `sub rsp, 16`                                             | It makes `rsp` 16 smaller. That takes 16 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 31       | `mov dword [rsp], 30`                                     | It copies the number 30 into the memory at the address in `rsp` (4 bytes). The old number there is gone. No flag changes. |
| 32       | `mov dword [rsp+4], 12`                                   | It copies the number 12 into the memory at the address in `rsp` plus 4 (4 bytes). The old number there is gone. No flag changes. |
| 33       | `mov eax, [rsp]`                                          | It goes to the memory at the address in `rsp`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `add eax, [rsp+4]`                                        | It adds the number in memory at the address in `rsp` plus 4 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 35       | `add rsp, 16`                                             | It adds 16 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 36       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 42       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `room` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK033
$ nasm -f elf64 room.asm
$ gcc room.o -o room
$ gdb -q ./room
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    sub    rsp,0x10
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 33 room
```

#### Step 1 of 7, line 30: `sub rsp, 16`

*make room for 16 bytes*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    sub    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555134     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x0000000000000000    0x0000000000000000
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
```

- **What:** `rsp` held `0x7fffffffe9d8`. The processor calculates 0x7fffffffe9d8 − 16 = 0x7fffffffe9c8 and puts the result into `rsp`. It makes room on the stack: 16 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9d8` and is now `0x7fffffffe9c8`. `rip` was `0x555555555130` and is now `0x555555555134`. The instruction is 4 bytes long (`48 83 ec 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 7, line 31: `mov dword [rsp], 30`

*store the first number*

```text
(gdb) x/i $rip
=> 0x555555555134 <main+4>:    mov    DWORD PTR [rsp],0x1e
(gdb) x/4xb 0x7fffffffe9c8
0x7fffffffe9c8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513b     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x000000000000001e    0x0000000000000000
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
(gdb) x/4xb 0x7fffffffe9c8
0x7fffffffe9c8:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9c8`. That is the address: `0x7fffffffe9c8`. It puts the number 30 (in hex `0x1e`) into the memory at `[rsp]`. That fills 4 bytes. Before, the memory at `[rsp]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555134` and is now `0x55555555513b`. The instruction is 7 bytes long (`c7 04 24 1e 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe9c8` were `00 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 3 of 7, line 32: `mov dword [rsp+4], 12`

*store the second number*

```text
(gdb) x/i $rip
=> 0x55555555513b <main+11>:    mov    DWORD PTR [rsp+0x4],0xc
(gdb) x/4xb 0x7fffffffe9cc
0x7fffffffe9cc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555143     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x0000000c0000001e    0x0000000000000000
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
(gdb) x/4xb 0x7fffffffe9cc
0x7fffffffe9cc:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9c8`. It calculates `rsp+0x4` and gets `0x7fffffffe9cc`. It puts the number 12 (in hex `0xc`) into the memory at `[rsp+4]`. That fills 4 bytes. Before, the memory at `[rsp+4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555513b` and is now `0x555555555143`. The instruction is 8 bytes long (`c7 44 24 04 0c 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7fffffffe9cc` were `00 00 00 00` and are now `0c 00 00 00`. The lowest byte stands first. As a number that is 12 (in hex `0xc`).

#### Step 4 of 7, line 33: `mov eax, [rsp]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+19>:    mov    eax,DWORD PTR [rsp]
(gdb) x/4xb 0x7fffffffe9c8
0x7fffffffe9c8:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555146     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x0000000c0000001e    0x0000000000000000
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
(gdb) x/4xb 0x7fffffffe9c8
0x7fffffffe9c8:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9c8`. That is the address: `0x7fffffffe9c8`. It copies 4 bytes from the memory at `[rsp]` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1e`. `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`8b 04 24`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9c8`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 5 of 7, line 34: `add eax, [rsp+4]`

*add the second number*

```text
(gdb) x/i $rip
=> 0x555555555146 <main+22>:    add    eax,DWORD PTR [rsp+0x4]
(gdb) x/4xb 0x7fffffffe9cc
0x7fffffffe9cc:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555514a     <main+26>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x0000000c0000001e    0x0000000000000000
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
(gdb) x/4xb 0x7fffffffe9cc
0x7fffffffe9cc:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds `0x7fffffffe9c8`. It calculates `rsp+0x4` and gets `0x7fffffffe9cc`. `eax` held 30 (in hex `0x1e`). The memory at `[rsp+4]` holds 12 (in hex `0xc`). The processor calculates 30 + 12 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1e` and is now `0x2a`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`03 44 24 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe9cc`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 6 of 7, line 35: `add rsp, 16`

*give the room back*

```text
(gdb) x/i $rip
=> 0x55555555514a <main+26>:    add    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d8     0x7fffffffe9d8       * rip    0x55555555514e     <main+30>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d8:    0x00007ffff7c2a601    0x00007fffffffeac0
0x7fffffffe9e8:    0x00007fffffffeb08    0x00000001f7fc0000
0x7fffffffe9f8:    0x0000555555555130    0x00007fffffffea40
0x7fffffffea08:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 + 16 = 0x7fffffffe9d8 and puts the result into `rsp`. It gives 16 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d8`. `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`48 83 c4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 7, line 36: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555514e <main+30>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb18     140737488349976        r12 0x7fffffffeb08     140737488349960        es     0x0                0
  rsi 0x7fffffffeb08     140737488349960        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea80     0x7fffffffea80         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9e0     0x7fffffffe9e0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9e0:    0x00007fffffffeac0    0x00007fffffffeb08
0x7fffffffe9f0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffea00:    0x00007fffffffea40    0x00007ffff7fe2d46
0x7fffffffea10:    0x0000000000000000    0x8026a7a600ff6a5d
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9d8` and is now `0x7fffffffe9e0`. `rip` was `0x55555555514e` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9d8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `overflow.asm`: the source code

```nasm
;
; FILE: overflow.asm
;
; DESCRIPTION:
; Fills the stack until it is full. It crashes on purpose.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Pushes the same number without end.
;
; @details At some point there is no memory left below rsp.
;
; @param   None
; @retval  None
;
main:
.main_Next:
  push      rax                                                 ; put 8 bytes on the stack
  jmp       .main_Next                                          ; and again, without end

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                                                   | The function `main` begins here. What it does: Pushes the same number without end. |
| 29       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 30       | `push rax`                                                | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 31       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 37       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `overflow` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK033
$ nasm -f elf64 overflow.asm
$ gcc overflow.o -o overflow
$ gdb -q ./overflow
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    push   rax
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 33 overflow
```

#### Step 1 of 4, line 30: `push rax`

*put 8 bytes on the stack*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555131     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007ffff7e19de8    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0x7ffff7e19de8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555130` and is now `0x555555555131`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `e8 9d e1 f7 ff 7f 00 00`. As a number that is `0x7ffff7e19de8`.

#### Step 2 of 4, line 31: `jmp .main_Next`

*and again, without end*

```text
(gdb) x/i $rip
=> 0x555555555131 <main+1>:    jmp    0x555555555130 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555130     <main>              gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007ffff7e19de8    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555131` and is now `0x555555555130`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 4, line 30: `push rax`

*put 8 bytes on the stack*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555131     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7e19de8    0x00007ffff7e19de8
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7ffff7e19de8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555130` and is now `0x555555555131`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `e8 9d e1 f7 ff 7f 00 00`. As a number that is `0x7ffff7e19de8`.

#### Step 4 of 4, line 31: `jmp .main_Next`

*and again, without end*

```text
(gdb) x/i $rip
=> 0x555555555131 <main+1>:    jmp    0x555555555130 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555130     <main>              gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7e19de8    0x00007ffff7e19de8
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555131` and is now `0x555555555130`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

This program goes on. But from here on it only repeats lines that you have already seen, with other numbers. So we stop here.

---

## `digits.asm`: the source code

```nasm
;
; FILE: digits.asm
;
; DESCRIPTION:
; Shows the digits of a number in the right order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 507                           ; number to show
BASE                          equ 10                            ; divide by this

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a number into letters.
;
; @details Division finds the last digit first. The stack turns the order around.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BASE                                          ; load the divisor
  mov       r13d, 0                                             ; no digit is on the stack
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rdi                                                 ; take the last digit off
  add       edi, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
.main_End:
  mov       edi, 10                                             ; load the code for a new line
  call      Put                                                 ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; @brief   Shows one letter.
;
; @details rsp may lie anywhere, so it is rounded down first. rbp keeps the old one.
;
; @param   edi  the letter
; @retval  None
;
Put:
.Put_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; remember where rsp is
  and       rsp, -16                                            ; round down to 16 bytes
.Put_Show:
  call      putchar wrt ..plt                                   ; show the letter
.Put_Pop_Registers:
  mov       rsp, rbp                                            ; go back to the old place
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller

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
| 14       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `NUMBER equ 507`                                          | It gives a number a name: `NUMBER` means `507` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `BASE equ 10`                                             | It gives a number a name: `BASE` means `10` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 35       | `main:`                                                   | The function `main` begins here. What it does: Turns a number into letters. |
| 36       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 37       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 38       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 39       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 40       | `mov ebx, NUMBER`                                         | It puts the number `NUMBER` (that is 507) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 41       | `mov r12d, BASE`                                          | It puts the number `BASE` (that is 10) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 42       | `mov r13d, 0`                                             | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 43       | `.main_Split:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Split`. |
| 44       | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 45       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 46       | `div r12d`                                                | It divides the number in `edx` and `eax` together by the number in `r12d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 47       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 48       | `push rdx`                                                | It puts the number in `rdx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `inc r13d`                                                | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 50       | `cmp ebx, 0`                                              | It compares the number in `ebx` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jne .main_Split`                                         | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Split`. If no, it simply goes on with the next line. |
| 52       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 53       | `pop rdi`                                                 | It takes the top number from the stack and puts it into `rdi`, then `rsp` becomes 8 larger. No flag changes. |
| 54       | `add edi, '0'`                                            | It adds the letter 0 (code 48) to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 55       | `call Put`                                                | It calls the function `Put`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put`. When `Put` is done, its `ret` comes back to the next line. What `Put` does: Shows one letter. |
| 56       | `dec r13d`                                                | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 57       | `jnz .main_Show`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 58       | `.main_End:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_End`. |
| 59       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 60       | `call Put`                                                | It calls the function `Put`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put`. When `Put` is done, its `ret` comes back to the next line. What `Put` does: Shows one letter. |
| 61       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 62       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 64       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `Put:`                                                    | The function `Put` begins here. What it does: Shows one letter. |
| 77       | `.Put_Push_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Push_Registers`. |
| 78       | `push rbp`                                                | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `mov rbp, rsp`                                            | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 80       | `and rsp, -16`                                            | It keeps the bits of `rsp` where the number -16 also has a 1, and sets all others to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 81       | `.Put_Show:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Show`. |
| 82       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 83       | `.Put_Pop_Registers:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Pop_Registers`. |
| 84       | `mov rsp, rbp`                                            | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 85       | `pop rbp`                                                 | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 86       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `digits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK033
$ nasm -f elf64 digits.asm
$ gcc digits.o -o digits
$ gdb -q ./digits
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 33 digits
```

The other steps follow in [Week 34a](../WEEK034/WEEK034a.md).

---

## More Programs

The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `calculator` (16), `fixed` (6), `order` (7), `trace` (8), `undo` (11).

[Back to Week 33](WEEK033.md)
