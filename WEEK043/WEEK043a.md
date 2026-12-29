# Week 43a: Every Line and Every Step in GDB

This is the second notebook of [Week 43](WEEK043.md), *Project: Guess the Number, Your First Complete Game*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `compare.asm`: the source code

```nasm
;
; FILE: compare.asm
;
; DESCRIPTION:
; Step 1 of the project: one single guess.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

SECRET                        equ 70                            ; the number to find

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "Your guess: ", 0                                   ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Right:
  db        "Right!", 10, 0                                     ; line for the secret number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares one guess with the secret number.
;
; @details There are three answers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Ask:
  lea       rdi, [Text_Ask]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Format]                                       ; load address of the format
  lea       rsi, [Guess]                                        ; load address of the guess
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the guess
.main_Compare:
  lea       rdi, [Text_Low]                                     ; expect that it is too low
  cmp       dword [Guess], SECRET                               ; compare both numbers
  jl        .main_Show                                          ; branch if it is less
  lea       rdi, [Text_High]                                    ; expect that it is too high
  jg        .main_Show                                          ; branch if it is greater
  lea       rdi, [Text_Right]                                   ; it must be right
.main_Show:
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the chosen line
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern scanf`                                            | `scanf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `SECRET equ 70`                                           | It gives a number a name: `SECRET` means `70` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Ask:`                                               | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 27       | `db "Your guess: ", 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Format:`                                                 | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 29       | `db "%d", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text_Low:`                                               | A name for the memory that follows. In the code, `Text_Low` is the address of its first byte, and `[Text_Low]` is what lies there. |
| 31       | `db "Too low.", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `Text_High:`                                              | A name for the memory that follows. In the code, `Text_High` is the address of its first byte, and `[Text_High]` is what lies there. |
| 33       | `db "Too high.", 10, 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Right:`                                             | A name for the memory that follows. In the code, `Text_Right` is the address of its first byte, and `[Text_Right]` is what lies there. |
| 35       | `db "Right!", 10, 0`                                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `Guess:`                                                  | A name for the memory that follows. In the code, `Guess` is the address of its first byte, and `[Guess]` is what lies there. |
| 43       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Compares one guess with the secret number. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `.main_Ask:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 63       | `lea rdi, [Text_Ask]`                                     | It works out the address of `Text_Ask` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 65       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `lea rdi, [Format]`                                       | It works out the address of `Format` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `lea rsi, [Guess]`                                        | It works out the address of `Guess` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `call scanf wrt ..plt`                                    | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `.main_Compare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 71       | `lea rdi, [Text_Low]`                                     | It works out the address of `Text_Low` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `cmp dword [Guess], SECRET`                               | It compares the number in memory at the place that is called `Guess` (4 bytes) with the number `SECRET` (that is 70). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 73       | `jl .main_Show`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 74       | `lea rdi, [Text_High]`                                    | It works out the address of `Text_High` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `jg .main_Show`                                           | It asks: was the first number greater, with a sign? The flags know it: yes means ZF is 0, and SF and OF are the same. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 76       | `lea rdi, [Text_Right]`                                   | It works out the address of `Text_Right` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 78       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 79       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `compare` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK043
$ nasm -f elf64 compare.asm
$ gcc compare.o -o compare
$ gdb -q ./compare
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < compare.in
Breakpoint 1, 0x0000555555555150 in main ()
(gdb) x/i $rip
=> 0x555555555150 <main>:    sub    rsp,0x8
```

This program waits for the keyboard. For the book we typed this, one after the other: `50`. It stands in the file `compare.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 43 compare
```

#### Step 1 of 21, line 61: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea18     140737488349720        r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffea08     140737488349704        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555154     <main.main_Ask>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8d8`. The processor calculates 0x7fffffffe8d8 − 8 = 0x7fffffffe8d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8d8` and is now `0x7fffffffe8d0`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 21, line 63: `lea rdi, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Ask>:    lea    rdi,[rip+0x2eb5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea18     140737488349720        r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffea08     140737488349704        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555515b     <main.main_Ask+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Ask`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 21, line 64: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Ask+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea18     140737488349720        r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffea08     140737488349704        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555515d     <main.main_Ask+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 65: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Ask+9>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555162     <main.main_Ask+14>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xc`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffea18` and is now `0x0`. `rsi` was `0x7fffffffea08` and is now `0x3`. `rdi` was `0x555555558010` and is now `0x7fffffffe6f0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 21, line 66: `lea rdi, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Ask+14>:    lea    rdi,[rip+0x2eb4]        # 0x55555555801d
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555169     <main.main_Ask+21>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801d` goes into `rdi`. This is the address of `Format`.
- **Registers:**  `rdi` was `0x7fffffffe6f0` and is now `0x55555555801d`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d b4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 67: `lea rsi, [Guess]`

*load address of the guess*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Ask+21>:    lea    rsi,[rip+0x2ed4]        # 0x555555558044
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x555555558044     93824992247876         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555170     <main.main_Ask+28>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558044` goes into `rsi`. This is the address of `Text_Right+15`.
- **Registers:**  `rsi` was `0x3` and is now `0x555555558044`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 35 d4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Ask+28>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x555555558044     93824992247876         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555172     <main.main_Ask+30>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xc` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 69: `call scanf wrt ..plt`

*wait for the guess*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Ask+30>:    call   0x555555555040 <scanf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555177
(gdb) continue
(gdb) info registers
* rax 0x1                1                    * r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555177     <main.main_Compare>   gs_base 0x0                0
* r8  0x2                2                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `scanf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rsi` was `0x555555558044` and is now `0x32`. `rdi` was `0x55555555801d` and is now `0x7fffffffe390`. `r8` was `0x20` and is now `0x2`. `r9` was `0x0` and is now `0x7fffffffe390`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555177`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 21, line 71: `lea rdi, [Text_Low]`

*expect that it is too low*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Compare>:    lea    rdi,[rip+0x2ea2]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555517e     <main.main_Compare+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Text_Low`.
- **Registers:**  `rdi` was `0x7fffffffe390` and is now `0x555555558020`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 72: `cmp dword [Guess], SECRET`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Compare+7>:    cmp    DWORD PTR [rip+0x2ebf],0x46        # 0x555555558044
(gdb) x/4xb 0x555555558044
0x555555558044:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555185     <main.main_Compare+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558044
0x555555558044:    0x32    0x00    0x00    0x00
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558044`. That is the place that we call `Text_Right+15`. `cmp` compares the memory at `[Guess]`, which holds 50 (in hex `0x32`), with the number 70 (in hex `0x46`). Secretly it subtracts: 50 − 70 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555185`. The instruction is 7 bytes long (`83 3d bf 2e 00 00 46`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558044` (`Text_Right+15`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 11 of 21, line 73: `jl .main_Show`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Compare+14>:    jl     0x555555555197 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555197     <main.main_Show>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555197`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 78: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Show>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555199     <main.main_Show+2>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555197` and is now `0x555555555199`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 21, line 79: `call printf wrt ..plt`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Show+2>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555519e
(gdb) continue
(gdb) info registers
* rax 0x9                9                    * r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555558020     93824992247840         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555519e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rsi` was `0x32` and is now `0x7fffffffe721`. `rdi` was `0x555555558020` and is now `0x7fffffffe6f0`. `r9` was `0x7fffffffe390` and is now `0x4`. `r10` was `0x0` and is now `0x555555558020`. `rip` was `0x555555555199` and is now `0x55555555519e`. The instruction is 5 bytes long (`e8 92 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 21, line 81: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555558020     93824992247840         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x5555555551a0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x55555555519e` and is now `0x5555555551a0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555558020     93824992247840         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8d8     0x7fffffffe8d8       * rip    0x5555555551a4     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d8:    0x00007ffff7c2a601    0x00007fffffffe9c0
0x7fffffffe8e8:    0x00007fffffffea08    0x00000001f7fc0000
0x7fffffffe8f8:    0x0000555555555150    0x00007fffffffe940
0x7fffffffe908:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8d0`. The processor calculates 0x7fffffffe8d0 + 8 = 0x7fffffffe8d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8d0` and is now `0x7fffffffe8d8`. `rip` was `0x5555555551a0` and is now `0x5555555551a4`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 21, line 83: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555558020     93824992247840         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
0x7fffffffe910:    0x0000000000000000    0x6724012f6952110e
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8d8` and is now `0x7fffffffe8e0`. `rip` was `0x5555555551a4` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8d8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+53
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 17 of 21, line 73: `jl .main_Show`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Compare+14>:    jl     0x555555555197 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555187     <main.main_Compare+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`7c 10`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 74: `lea rdi, [Text_High]`

*expect that it is too high*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Compare+16>:    lea    rdi,[rip+0x2e9c]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555518e     <main.main_Compare+…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_High`.
- **Registers:**  `rdi` was `0x555555558020` and is now `0x55555555802a`. `rip` was `0x555555555187` and is now `0x55555555518e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 21, line 75: `jg .main_Show`

*branch if it is greater*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Compare+23>:    jg     0x555555555197 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555197     <main.main_Show>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555197`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+53
(gdb) continue
(gdb) set $eflags ^= 0x80
(gdb) tbreak *main+62
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 20 of 21, line 75: `jg .main_Show`

*branch if it is greater*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Compare+23>:    jg     0x555555555197 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555190     <main.main_Compare+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10253            [ CF AF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater, with a sign? That is so when ZF is 0, and SF and OF are the same. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`7f 07`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 21, line 76: `lea rdi, [Text_Right]`

*it must be right*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Compare+25>:    lea    rdi,[rip+0x2e9e]        # 0x555555558035
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555197     <main.main_Show>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10253            [ CF AF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x72    0x20    0x67    0x75    0x65
0x555555558018:    0x73    0x73    0x3a    0x20    0x00    0x25    0x64    0x00
0x555555558020:    0x54    0x6f    0x6f    0x20    0x6c    0x6f    0x77    0x2e
0x555555558028:    0x0a    0x00    0x54    0x6f    0x6f    0x20    0x68    0x69
0x555555558030:    0x67    0x68    0x2e    0x0a    0x00    0x52    0x69    0x67
0x555555558038:    0x68    0x74    0x21    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558035` goes into `rdi`. This is the address of `Text_Right`.
- **Registers:**  `rdi` was `0x55555555802a` and is now `0x555555558035`. `rip` was `0x555555555190` and is now `0x555555555197`. The instruction is 7 bytes long (`48 8d 3d 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `guess.asm`: the source code

```nasm
;
; FILE: guess.asm
;
; DESCRIPTION:
; The finished project: guess the number.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input
extern time                                                     ; seconds since the year 1970

global main                                                     ; let the linker see main

HIGHEST                       equ 100                           ; largest secret number
TRIES                         equ 7                             ; how many guesses the player has

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text_Start:
  db        "I think of a number from 1 to %d.", 10             ; first line
  db        "You have %d tries.", 10, 0                         ; second line
Text_Ask:
  db        "Guess %d: ", 0                                     ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Low:
  db        "Too low.", 10, 0                                   ; line for a small number
Text_High:
  db        "Too high.", 10, 0                                  ; line for a large number
Text_Won:
  db        "Right! Tries: %d", 10, 0                           ; line for the winner
Text_Lost:
  db        "It was %d. Next time!", 10, 0                      ; line for the loser

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Guess:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   edi  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, edi                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Asks until the player types a number.
;
; @details What scanf did not understand is thrown away, up to the Enter key.
;
; @param   edi  number of the try
; @retval  eax  1 for a guess, 0 if there is no more input
;
Read_Guess:
.Read_Guess_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, edi                                            ; keep the number of the try
.Read_Guess_Ask:
  lea       rdi, [Text_Ask]                                     ; load address of the line
  mov       esi, ebx                                            ; load the number of the try
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Format]                                       ; load address of the format
  lea       rsi, [Guess]                                        ; load address of the guess
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the guess
  cmp       eax, 1                                              ; was one number understood?
  je        .Read_Guess_Pop_Registers                           ; yes, return 1
.Read_Guess_Clean:
  call      getchar wrt ..plt                                   ; take one letter away
  cmp       eax, 10                                             ; was it the Enter key?
  je        .Read_Guess_Ask                                     ; yes, ask again
  cmp       eax, -1                                             ; is there no more input?
  jne       .Read_Guess_Clean                                   ; there is, take the next one away
  mov       eax, 0                                              ; nobody will answer any more
.Read_Guess_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays one game.
;
; @details ebx is the secret number, r12d is the number of the try.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
.main_Prepare:
  xor       edi, edi                                            ; time should only give it back
  call      time wrt ..plt                                      ; seconds since 1970
  mov       [Seed], eax                                         ; begin the row at another place
  mov       edi, HIGHEST                                        ; load the count of numbers
  call      Random                                              ; choose one
  lea       ebx, [rax+1]                                        ; from 1 to 100
  mov       r12d, 1                                             ; the first try
  lea       rdi, [Text_Start]                                   ; load address of the line
  mov       esi, HIGHEST                                        ; load the largest number
  mov       edx, TRIES                                          ; load the number of tries
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Next:
  mov       edi, r12d                                           ; load the number of the try
  call      Read_Guess                                          ; ask the player
  cmp       eax, 0                                              ; is there no more input?
  je        .main_Lost                                          ; then the game is over
.main_Compare:
  lea       rdi, [Text_Low]                                     ; expect that it is too low
  cmp       [Guess], ebx                                        ; compare with the secret number
  je        .main_Won                                           ; branch if both are equal
  jl        .main_Hint                                          ; branch if it is less
  lea       rdi, [Text_High]                                    ; it is too high
.main_Hint:
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the hint
  inc       r12d                                                ; go to the next try
  cmp       r12d, TRIES                                         ; compare with the last one
  jle       .main_Next                                          ; repeat until all are used
.main_Lost:
  lea       rdi, [Text_Lost]                                    ; load address of the sad line
  mov       esi, ebx                                            ; load the secret number
  jmp       .main_Show                                          ; skip the other part
.main_Won:
  lea       rdi, [Text_Won]                                     ; load address of the good line
  mov       esi, r12d                                           ; load the number of tries
.main_Show:
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the last line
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
| 14       | `extern getchar`                                          | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern scanf`                                            | `scanf` is not in this file. The linker finds it in a library. |
| 17       | `extern time`                                             | `time` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `HIGHEST equ 100`                                         | It gives a number a name: `HIGHEST` means `100` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `TRIES equ 7`                                             | It gives a number a name: `TRIES` means `7` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Seed:`                                                   | A name for the memory that follows. In the code, `Seed` is the address of its first byte, and `[Seed]` is what lies there. |
| 30       | `dd 1`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 31       | `Text_Start:`                                             | A name for the memory that follows. In the code, `Text_Start` is the address of its first byte, and `[Text_Start]` is what lies there. |
| 32       | `db "I think of a number from 1 to %d.", 10`              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 33       | `db "You have %d tries.", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Ask:`                                               | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 35       | `db "Guess %d: ", 0`                                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Format:`                                                 | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 37       | `db "%d", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Text_Low:`                                               | A name for the memory that follows. In the code, `Text_Low` is the address of its first byte, and `[Text_Low]` is what lies there. |
| 39       | `db "Too low.", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `Text_High:`                                              | A name for the memory that follows. In the code, `Text_High` is the address of its first byte, and `[Text_High]` is what lies there. |
| 41       | `db "Too high.", 10, 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `Text_Won:`                                               | A name for the memory that follows. In the code, `Text_Won` is the address of its first byte, and `[Text_Won]` is what lies there. |
| 43       | `db "Right! Tries: %d", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 44       | `Text_Lost:`                                              | A name for the memory that follows. In the code, `Text_Lost` is the address of its first byte, and `[Text_Lost]` is what lies there. |
| 45       | `db "It was %d. Next time!", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 51       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 52       | `Guess:`                                                  | A name for the memory that follows. In the code, `Guess` is the address of its first byte, and `[Guess]` is what lies there. |
| 53       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 59       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 69       | `Random:`                                                 | The function `Random` begins here. What it does: Gives a number that looks like chance. |
| 70       | `.Random_Next:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Next`. |
| 71       | `mov ecx, edi`                                            | It copies the number in `edi` into `ecx`. `edi` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `imul eax, [Seed], 1103515245`                            | It multiplies the number in memory at the place that is called `Seed` by 1103515245 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 73       | `add eax, 12345`                                          | It adds the number 12345 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 74       | `mov [Seed], eax`                                         | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 75       | `.Random_Cut:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Cut`. |
| 76       | `shr eax, 16`                                             | It moves all bits of `eax` 16 places to the right. Zeros come in at the left. That is the same as dividing by 65536, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 77       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 78       | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 79       | `mov eax, edx`                                            | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 80       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 90       | `Read_Guess:`                                             | The function `Read_Guess` begins here. What it does: Asks until the player types a number. |
| 91       | `.Read_Guess_Push_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Push_Registers`. |
| 92       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 94       | `.Read_Guess_Ask:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Ask`. |
| 95       | `lea rdi, [Text_Ask]`                                     | It works out the address of `Text_Ask` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 97       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 98       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 99       | `lea rdi, [Format]`                                       | It works out the address of `Format` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `lea rsi, [Guess]`                                        | It works out the address of `Guess` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `call scanf wrt ..plt`                                    | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. The words `wrt ..plt` let the linker find it in a library. |
| 103      | `cmp eax, 1`                                              | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 104      | `je .Read_Guess_Pop_Registers`                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Guess_Pop_Registers`. If no, it simply goes on with the next line. |
| 105      | `.Read_Guess_Clean:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Clean`. |
| 106      | `call getchar wrt ..plt`                                  | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. The words `wrt ..plt` let the linker find it in a library. |
| 107      | `cmp eax, 10`                                             | It compares the number in `eax` (4 bytes) with the number 10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 108      | `je .Read_Guess_Ask`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Guess_Ask`. If no, it simply goes on with the next line. |
| 109      | `cmp eax, -1`                                             | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 110      | `jne .Read_Guess_Clean`                                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Read_Guess_Clean`. If no, it simply goes on with the next line. |
| 111      | `mov eax, 0`                                              | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 112      | `.Read_Guess_Pop_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Guess_Pop_Registers`. |
| 113      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 124      | `main:`                                                   | The function `main` begins here. What it does: Plays one game. |
| 125      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 126      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 127      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 128      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 129      | `.main_Prepare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Prepare`. |
| 130      | `xor edi, edi`                                            | It compares `edi` with itself, bit by bit. Equal bits give 0, so `edi` becomes 0. This is the short way to write 0 into a register. Writing to `edi` sets the upper half of `rdi` to 0. ZF becomes 1. |
| 131      | `call time wrt ..plt`                                     | It calls the function `time`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `time`. When `time` is done, its `ret` comes back to the next line. What `time` does: seconds since the year 1970. The words `wrt ..plt` let the linker find it in a library. |
| 132      | `mov [Seed], eax`                                         | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 133      | `mov edi, HIGHEST`                                        | It puts the number `HIGHEST` (that is 100) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 134      | `call Random`                                             | It calls the function `Random`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Random`. When `Random` is done, its `ret` comes back to the next line. What `Random` does: Gives a number that looks like chance. |
| 135      | `lea ebx, [rax+1]`                                        | It works out the address in `rax` plus 1 and puts this address into `ebx`. It only calculates: it does not read the memory. No flag changes. |
| 136      | `mov r12d, 1`                                             | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 137      | `lea rdi, [Text_Start]`                                   | It works out the address of `Text_Start` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 138      | `mov esi, HIGHEST`                                        | It puts the number `HIGHEST` (that is 100) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 139      | `mov edx, TRIES`                                          | It puts the number `TRIES` (that is 7) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 140      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 141      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 142      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 143      | `mov edi, r12d`                                           | It copies the number in `r12d` into `edi`. `r12d` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 144      | `call Read_Guess`                                         | It calls the function `Read_Guess`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Guess`. When `Read_Guess` is done, its `ret` comes back to the next line. What `Read_Guess` does: Asks until the player types a number. |
| 145      | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 146      | `je .main_Lost`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Lost`. If no, it simply goes on with the next line. |
| 147      | `.main_Compare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 148      | `lea rdi, [Text_Low]`                                     | It works out the address of `Text_Low` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 149      | `cmp [Guess], ebx`                                        | It compares the number in memory at the place that is called `Guess` (4 bytes) with the number in `ebx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 150      | `je .main_Won`                                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Won`. If no, it simply goes on with the next line. |
| 151      | `jl .main_Hint`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Hint`. If no, it simply goes on with the next line. |
| 152      | `lea rdi, [Text_High]`                                    | It works out the address of `Text_High` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 153      | `.main_Hint:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Hint`. |
| 154      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 155      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 156      | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 157      | `cmp r12d, TRIES`                                         | It compares the number in `r12d` (4 bytes) with the number `TRIES` (that is 7). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 158      | `jle .main_Next`                                          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 159      | `.main_Lost:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lost`. |
| 160      | `lea rdi, [Text_Lost]`                                    | It works out the address of `Text_Lost` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 161      | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 162      | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 163      | `.main_Won:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Won`. |
| 164      | `lea rdi, [Text_Won]`                                     | It works out the address of `Text_Won` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 165      | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 166      | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 167      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 168      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 169      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 170      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 171      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 172      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 173      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 174      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 180      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `guess` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK043
$ nasm -f elf64 guess.asm
$ gcc guess.o -o guess
$ gdb -q ./guess
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < guess.in
Breakpoint 1, 0x00005555555551d4 in main ()
(gdb) x/i $rip
=> 0x5555555551d4 <main>:    push   rbx
```

This program waits for the keyboard. Here nobody types anything, so the file is empty. It lies in the file `guess.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 43 guess
```

#### Step 1 of 73, line 126: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d4 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x5555555551d5     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
0x7fffffffe810:    0x00007fffffffe850    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e8` becomes `0x7fffffffe7e0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7e0`. `rip` was `0x5555555551d4` and is now `0x5555555551d5`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7e0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 73, line 127: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x5555555551d7     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
0x7fffffffe808:    0x00005555555551d4    0x00007fffffffe850
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7e0` becomes `0x7fffffffe7d8`. Then the number `0x7fffffffe918` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7d8`. `rip` was `0x5555555551d5` and is now `0x5555555551d7`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7d8`, holds `18 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe918`.

#### Step 3 of 73, line 128: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d7 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551db     <main.main_Prepare>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `rsp` held `0x7fffffffe7d8`. The processor calculates 0x7fffffffe7d8 − 8 = 0x7fffffffe7d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551d7` and is now `0x5555555551db`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 73, line 130: `xor edi, edi`

*time should only give it back*

```text
(gdb) x/i $rip
=> 0x5555555551db <main.main_Prepare>:    xor    edi,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551dd     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edi`. Before, it held `1`.
- **Registers:**  `rdi` was `0x1` and is now `0x0`. `rip` was `0x5555555551db` and is now `0x5555555551dd`. The instruction is 2 bytes long (`31 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 73, line 131: `call time wrt ..plt`

*seconds since 1970*

```text
(gdb) x/i $rip
=> 0x5555555551dd <main.main_Prepare+2>:    call   0x555555555050 <time@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6b318a7e         1798408830             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551e2     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It calls a function that we did not write: `time wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x6b318a7e`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x6b318a7e`. `rip` was `0x5555555551dd` and is now `0x5555555551e2`. The instruction is 5 bytes long (`e8 6e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 73, line 132: `mov [Seed], eax`

*begin the row at another place*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main.main_Prepare+7>:    mov    DWORD PTR [rip+0x2e28],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6b318a7e         1798408830             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551e8     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
(gdb) x/4xb 0x555555558010
0x555555558010:    0x7e    0x8a    0x31    0x6b
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x6b318a7e`. Before, the memory at `[Seed]` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551e2` and is now `0x5555555551e8`. The instruction is 6 bytes long (`89 05 28 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `01 00 00 00` and are now `7e 8a 31 6b`. The lowest byte stands first. As a number that is `0x6b318a7e`.

#### Step 7 of 73, line 133: `mov edi, HIGHEST`

*load the count of numbers*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main.main_Prepare+13>:    mov    edi,0x64
(gdb) stepi
(gdb) info registers
  rax 0x6b318a7e         1798408830             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551ed     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It puts the number 100 (in hex `0x64`) into `edi`. That fills 4 bytes. Before, `edi` held `0`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x0` and is now `0x64`. `rip` was `0x5555555551e8` and is now `0x5555555551ed`. The instruction is 5 bytes long (`bf 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 73, line 134: `call Random`

*choose one*

```text
(gdb) x/i $rip
=> 0x5555555551ed <main.main_Prepare+18>:    call   0x555555555170 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x6b318a7e         1798408830             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555170     <Random.Random_Next>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551f2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7c8`. `rip` was `0x5555555551ed` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c8`, holds `f2 51 55 55 55 55 00 00`. As a number that is `0x5555555551f2`.

#### Step 9 of 73, line 71: `mov ecx, edi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <Random.Random_Next>:    mov    ecx,edi
(gdb) stepi
(gdb) info registers
  rax 0x6b318a7e         1798408830             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555172     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `ecx`. The number is 100 (in hex `0x64`). Before, `ecx` held `0x55557da8`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557da8` and is now `0x64`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`89 f9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 73, line 72: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x555555555172 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x2e94],0x41c64e6d        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x7e    0x8a    0x31    0x6b
(gdb) stepi
(gdb) info registers
* rax 0xd7be5ba6         3619576742             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x55555555517c     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
(gdb) x/4xb 0x555555558010
0x555555558010:    0x7e    0x8a    0x31    0x6b
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It multiplies with a sign: 0x6b318a7e × 0x41c64e6d = -675390554. The result goes into `eax`.
- **Registers:**  `rax` was `0x6b318a7e` and is now `0xd7be5ba6`. `rip` was `0x555555555172` and is now `0x55555555517c`. The instruction is 10 bytes long (`69 05 94 2e 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558010` (`Seed`): `7e 8a 31 6b`. The lowest byte stands first. Reading does not change them. As a number that is `0x6b318a7e`.

#### Step 11 of 73, line 73: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x55555555517c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0xd7be8bdf         3619589087             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555181     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** `eax` held `0xd7be5ba6` (with a sign that is -675390554). The processor calculates -675390554 + 12345 = -675378209 and puts the result into `eax`.
- **Registers:**  `rax` was `0xd7be5ba6` and is now `0xd7be8bdf`. `rip` was `0x55555555517c` and is now `0x555555555181`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 12 of 73, line 74: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x555555555181 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x2e89],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x7e    0x8a    0x31    0x6b
(gdb) stepi
(gdb) info registers
  rax 0xd7be8bdf         3619589087             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555187     <Random.Random_Cut>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
(gdb) x/4xb 0x555555558010
0x555555558010:    0xdf    0x8b    0xbe    0xd7
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0xd7be8bdf` (with a sign that is -675378209). Before, the memory at `[Seed]` held `0x6b318a7e`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555187`. The instruction is 6 bytes long (`89 05 89 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `7e 8a 31 6b` and are now `df 8b be d7`. The lowest byte stands first. As a number that is `0xd7be8bdf` (with a sign that is -675378209).

#### Step 13 of 73, line 76: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x555555555187 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0xd7be             55230                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe928     140737488349480        r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x55555555518a     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1101 0111 1011 1110 1000 1011 1101 1111 before = -6753782090000 0000 0000 0000 1101 0111 1011 1110 after = 55230`
- **Registers:**  `rax` was `0xd7be8bdf` and is now `0xd7be`. `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 73, line 77: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555518a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xd7be             55230                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x55555555518c     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffe928` (with a sign that is -5848).
- **Registers:**  `rdx` was `0x7fffffffe928` and is now `0x0`. `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 73, line 78: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x55555555518c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x228              552                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
* rdx 0x1e               30                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x55555555518e     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 55230. It is divided by `ecx`, which is 100. Division gives two results: 55230 : 100 = 552, remainder 30. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xd7be` and is now `0x228`. `rdx` was `0x0` and is now `0x1e`. `rip` was `0x55555555518c` and is now `0x55555555518e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 73, line 79: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x55555555518e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555190     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x00005555555551f2    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held 552 (in hex `0x228`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x228` and is now `0x1e`. `rip` was `0x55555555518e` and is now `0x555555555190`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 73, line 80: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555190 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551f2     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551f2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7d0`. `rip` was `0x555555555190` and is now `0x5555555551f2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7c8`. There stood `f2 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 18 of 73, line 135: `lea ebx, [rax+1]`

*from 1 to 100*

```text
(gdb) x/i $rip
=> 0x5555555551f2 <main.main_Prepare+23>:    lea    ebx,[rax+0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                     r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551f5     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 30 (in hex `0x1e`). The result 31 (in hex `0x1f`) goes into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x1f`. `rip` was `0x5555555551f2` and is now `0x5555555551f5`. The instruction is 3 bytes long (`8d 58 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 73, line 136: `mov r12d, 1`

*the first try*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main.main_Prepare+26>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                   * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x5555555551fb     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe918` (with a sign that is -5864). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe918` and is now `0x1`. `rip` was `0x5555555551f5` and is now `0x5555555551fb`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 73, line 137: `lea rdi, [Text_Start]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551fb <main.main_Prepare+32>:    lea    rdi,[rip+0x2e12]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                     r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe918     140737488349464        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555202     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text_Start`.
- **Registers:**  `rdi` was `0x64` and is now `0x555555558014`. `rip` was `0x5555555551fb` and is now `0x555555555202`. The instruction is 7 bytes long (`48 8d 3d 12 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 73, line 138: `mov esi, HIGHEST`

*load the largest number*

```text
(gdb) x/i $rip
=> 0x555555555202 <main.main_Prepare+39>:    mov    esi,0x64
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x1e               30                     r12 0x1                1                      es     0x0                0
* rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555207     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It puts the number 100 (in hex `0x64`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe918` (with a sign that is -5864). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe918` and is now `0x64`. `rip` was `0x555555555202` and is now `0x555555555207`. The instruction is 5 bytes long (`be 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 73, line 139: `mov edx, TRIES`

*load the number of tries*

```text
(gdb) x/i $rip
=> 0x555555555207 <main.main_Prepare+44>:    mov    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
* rdx 0x7                7                      r12 0x1                1                      es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555520c     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It puts the number `7` into `edx`. That fills 4 bytes. Before, `edx` held 30 (in hex `0x1e`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1e` and is now `0x7`. `rip` was `0x555555555207` and is now `0x55555555520c`. The instruction is 5 bytes long (`ba 07 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 73, line 140: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555520c <main.main_Prepare+49>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1f               31                     r10 0x0                0                      ss     0x2b               43
  rcx 0x64               100                    r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x1                1                      es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555520e     <main.main_Prepare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 30 (in hex `0x1e`).
- **Registers:**  `rax` was `0x1e` and is now `0x0`. `rip` was `0x55555555520c` and is now `0x55555555520e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 73, line 141: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555520e <main.main_Prepare+51>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555213
(gdb) continue
(gdb) info registers
* rax 0x35               53                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                   * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555213     <main.main_Next>    gs_base 0x0                0
* r8  0x35               53                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 53 (in hex `0x35`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x35`. `rcx` was `0x64` and is now `0x0`. `rdx` was `0x7` and is now `0x0`. `rsi` was `0x64` and is now `0x7fffffffe620`. `rdi` was `0x555555558014` and is now `0x7fffffffe5f0`. `r8` was `0x7ffff7e12680` and is now `0x35`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555520e` and is now `0x555555555213`. The instruction is 5 bytes long (`e8 1d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 73, line 143: `mov edi, r12d`

*load the number of the try*

```text
(gdb) x/i $rip
=> 0x555555555213 <main.main_Next>:    mov    edi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555216     <main.main_Next+3>   gs_base 0x0                0
  r8  0x35               53                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It copies 4 bytes from `r12d` into `edi`. The number is `1`. Before, `edi` held `0xffffe5f0` (with a sign that is -6672). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x1`. `rip` was `0x555555555213` and is now `0x555555555216`. The instruction is 3 bytes long (`44 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 73, line 144: `call Read_Guess`

*ask the player*

```text
(gdb) x/i $rip
=> 0x555555555216 <main.main_Next+3>:    call   0x555555555191 <Read_Guess.Read_Guess_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x555555555191     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x000055555555521b    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555521b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Read_Guess`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7c8`. `rip` was `0x555555555216` and is now `0x555555555191`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c8`, holds `1b 52 55 55 55 55 00 00`. As a number that is `0x55555555521b`.

#### Step 27 of 73, line 92: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <Read_Guess.Read_Guess_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555555192     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7c8` becomes `0x7fffffffe7c0`. Then the number 31 (in hex `0x1f`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c0`, holds `1f 00 00 00 00 00 00 00`. As a number that is 31 (in hex `0x1f`).

#### Step 28 of 73, line 93: `mov ebx, edi`

*keep the number of the try*

```text
(gdb) x/i $rip
=> 0x555555555192 <Read_Guess.Read_Guess_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555555194     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `1`. Before, `ebx` held 31 (in hex `0x1f`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1f` and is now `0x1`. `rip` was `0x555555555192` and is now `0x555555555194`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 73, line 95: `lea rdi, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555194 <Read_Guess.Read_Guess_Ask>:    lea    rdi,[rip+0x2eaf]        # 0x55555555804a
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe620     140737488348704        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555804a     93824992247882         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x55555555519b     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804a` goes into `rdi`. This is the address of `Text_Ask`.
- **Registers:**  `rdi` was `0x1` and is now `0x55555555804a`. `rip` was `0x555555555194` and is now `0x55555555519b`. The instruction is 7 bytes long (`48 8d 3d af 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 73, line 96: `mov esi, ebx`

*load the number of the try*

```text
(gdb) x/i $rip
=> 0x55555555519b <Read_Guess.Read_Guess_Ask+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804a     93824992247882         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x55555555519d     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `1`. Before, `esi` held `0xffffe620` (with a sign that is -6624). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe620` and is now `0x1`. `rip` was `0x55555555519b` and is now `0x55555555519d`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 73, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519d <Read_Guess.Read_Guess_Ask+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804a     93824992247882         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x55555555519f     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x35               53                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 53 (in hex `0x35`).
- **Registers:**  `rax` was `0x35` and is now `0x0`. `rip` was `0x55555555519d` and is now `0x55555555519f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 73, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519f <Read_Guess.Read_Guess_Ask+11>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe611     140737488348689        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5e0     140737488348640        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551a4     <Read_Guess.Read_Gu…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rsi` was `0x1` and is now `0x7fffffffe611`. `rdi` was `0x55555555804a` and is now `0x7fffffffe5e0`. `r8` was `0x35` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555519f` and is now `0x5555555551a4`. The instruction is 5 bytes long (`e8 8c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 73, line 99: `lea rdi, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <Read_Guess.Read_Guess_Ask+16>:    lea    rdi,[rip+0x2eaa]        # 0x555555558055
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe611     140737488348689        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558055     93824992247893         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551ab     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558055` goes into `rdi`. This is the address of `Format`.
- **Registers:**  `rdi` was `0x7fffffffe5e0` and is now `0x555555558055`. `rip` was `0x5555555551a4` and is now `0x5555555551ab`. The instruction is 7 bytes long (`48 8d 3d aa 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 73, line 100: `lea rsi, [Guess]`

*load address of the guess*

```text
(gdb) x/i $rip
=> 0x5555555551ab <Read_Guess.Read_Guess_Ask+23>:    lea    rsi,[rip+0x2eea]        # 0x55555555809c
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x55555555809c     93824992247964         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558055     93824992247893         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551b2     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555809c` goes into `rsi`. This is the address of `Text_Lost+29`.
- **Registers:**  `rsi` was `0x7fffffffe611` and is now `0x55555555809c`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 35 ea 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 73, line 101: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Read_Guess.Read_Guess_Ask+30>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x55555555809c     93824992247964         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558055     93824992247893         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551b4     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 73, line 102: `call scanf wrt ..plt`

*wait for the guess*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Read_Guess.Read_Guess_Ask+32>:    call   0x555555555060 <scanf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xffffffff         4294967295           * r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                    * r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe280     140737488347776        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551b9     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It calls a function that we did not write: `scanf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0xffffffff`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xffffffff`. `rsi` was `0x55555555809c` and is now `0x55555555a020`. `rdi` was `0x555555558055` and is now `0x7fffffffe280`. `r9` was `0x0` and is now `0xffffffff`. `r10` was `0x1` and is now `0xffffffffffffffb0`. `rip` was `0x5555555551b4` and is now `0x5555555551b9`. The instruction is 5 bytes long (`e8 a7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 73, line 103: `cmp eax, 1`

*was one number understood?*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <Read_Guess.Read_Guess_Ask+37>:    cmp    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe280     140737488347776        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551bc     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551b9` and is now `0x5555555551bc`. The instruction is 3 bytes long (`83 f8 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 73, line 104: `je .Read_Guess_Pop_Registers`

*yes, return 1*

```text
(gdb) x/i $rip
=> 0x5555555551bc <Read_Guess.Read_Guess_Ask+40>:    je     0x5555555551d2 <Read_Guess.Read_Guess_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe280     140737488347776        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551be     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551bc` and is now `0x5555555551be`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 73, line 106: `call getchar wrt ..plt`

*take one letter away*

```text
(gdb) x/i $rip
=> 0x5555555551be <Read_Guess.Read_Guess_Clean>:    call   0x555555555040 <getchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
* rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
* rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551c3     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0xffffffff`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x0` and is now `0x7ffff7e10ee0`. `rdx` was `0x0` and is now `0x150`. `rdi` was `0x7fffffffe280` and is now `0x7ffff7e128e0`. `rip` was `0x5555555551be` and is now `0x5555555551c3`. The instruction is 5 bytes long (`e8 7d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 73, line 107: `cmp eax, 10`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <Read_Guess.Read_Guess_Clean+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551c6     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number 10 (in hex `0xa`). Secretly it subtracts: -1 − 10 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c3` and is now `0x5555555551c6`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 73, line 108: `je .Read_Guess_Ask`

*yes, ask again*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <Read_Guess.Read_Guess_Clean+8>:    je     0x555555555194 <Read_Guess.Read_Guess_Ask>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551c8     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`74 cc`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 73, line 109: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <Read_Guess.Read_Guess_Clean+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551cb     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with the number `0xffffffff`. Secretly it subtracts: -1 − -1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551c8` and is now `0x5555555551cb`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 73, line 110: `jne .Read_Guess_Clean`

*there is, take the next one away*

```text
(gdb) x/i $rip
=> 0x5555555551cb <Read_Guess.Read_Guess_Clean+13>:    jne    0x5555555551be <Read_Guess.Read_Guess_Clean>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551cd     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551cb` and is now `0x5555555551cd`. The instruction is 2 bytes long (`75 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 73, line 111: `mov eax, 0`

*nobody will answer any more*

```text
(gdb) x/i $rip
=> 0x5555555551cd <Read_Guess.Read_Guess_Clean+15>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1                1                      r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x5555555551d2     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x000000000000001f    0x000055555555521b
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `0xffffffff` (with a sign that is -1). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x5555555551cd` and is now `0x5555555551d2`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 73, line 113: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551d2 <Read_Guess.Read_Guess_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
* rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7c8     0x7fffffffe7c8       * rip    0x5555555551d3     <Read_Guess.Read_Gu…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c8:    0x000055555555521b    0x0000000000000000
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: 31 (in hex `0x1f`). Then `rsp` becomes 8 larger: `0x7fffffffe7c0` becomes `0x7fffffffe7c8`.
- **Registers:**  `rbx` was `0x1` and is now `0x1f`. `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7c8`. `rip` was `0x5555555551d2` and is now `0x5555555551d3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7c0`. There stood `1f 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 73, line 114: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <Read_Guess.Read_Guess_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555521b     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555521b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551d3` and is now `0x55555555521b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7c8`. There stood `1b 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 73, line 145: `cmp eax, 0`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x55555555521b <main.main_Next+8>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555521e     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555521b` and is now `0x55555555521e`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 73, line 146: `je .main_Lost`

*then the game is over*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+11>:    je     0x555555555248 <main.main_Lost>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555248     <main.main_Lost>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Lost`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555521e` and is now `0x555555555248`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 73, line 160: `lea rdi, [Text_Lost]`

*load address of the sad line*

```text
(gdb) x/i $rip
=> 0x555555555248 <main.main_Lost>:    lea    rdi,[rip+0x2e30]        # 0x55555555807f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555807f     93824992247935         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555524f     <main.main_Lost+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555807f` goes into `rdi`. This is the address of `Text_Lost`.
- **Registers:**  `rdi` was `0x7ffff7e128e0` and is now `0x55555555807f`. `rip` was `0x555555555248` and is now `0x55555555524f`. The instruction is 7 bytes long (`48 8d 3d 30 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 73, line 161: `mov esi, ebx`

*load the secret number*

```text
(gdb) x/i $rip
=> 0x55555555524f <main.main_Lost+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
* rsi 0x1f               31                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555807f     93824992247935         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555251     <main.main_Lost+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is 31 (in hex `0x1f`). Before, `esi` held `0x5555a020`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555555a020` and is now `0x1f`. `rip` was `0x55555555524f` and is now `0x555555555251`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 73, line 162: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x555555555251 <main.main_Lost+9>:    jmp    0x55555555525d <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x1f               31                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555807f     93824992247935         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555525d     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555251` and is now `0x55555555525d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 73, line 167: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555525d <main.main_Show>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x1f               31                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x1f               31                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555807f     93824992247935         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555525f     <main.main_Show+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555525d` and is now `0x55555555525f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 73, line 168: `call printf wrt ..plt`

*show the last line*

```text
(gdb) x/i $rip
=> 0x55555555525f <main.main_Show+2>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555264
(gdb) continue
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                   * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555264     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x7ffff7e10ee0` and is now `0x0`. `rdx` was `0x150` and is now `0x0`. `rsi` was `0x1f` and is now `0x7fffffffe621`. `rdi` was `0x55555555807f` and is now `0x7fffffffe5f0`. `r9` was `0xffffffff` and is now `0x0`. `r10` was `0xffffffffffffffb0` and is now `0x1`. `rip` was `0x55555555525f` and is now `0x555555555264`. The instruction is 5 bytes long (`e8 cc fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 73, line 170: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555264 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555266     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x555555555264` and is now `0x555555555266`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 73, line 171: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555266 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x55555555526a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007fffffffe918    0x0000000000000000
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
0x7fffffffe808:    0x00005555555551d4    0x00007fffffffe850
```

- **What:** `rsp` held `0x7fffffffe7d0`. The processor calculates 0x7fffffffe7d0 + 8 = 0x7fffffffe7d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7d8`. `rip` was `0x555555555266` and is now `0x55555555526a`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 56 of 73, line 172: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555526a <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1f               31                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x55555555526c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
0x7fffffffe810:    0x00007fffffffe850    0x00007ffff7fe2d46
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe918`. Then `rsp` becomes 8 larger: `0x7fffffffe7d8` becomes `0x7fffffffe7e0`.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7e0`. `r12` was `0x1` and is now `0x7fffffffe918`. `rip` was `0x55555555526a` and is now `0x55555555526c`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7d8`. There stood `18 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 57 of 73, line 173: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555526c <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7e8     0x7fffffffe7e8       * rip    0x55555555526d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e8:    0x00007ffff7c2a601    0x00007fffffffe8d0
0x7fffffffe7f8:    0x00007fffffffe918    0x00000001f7fc0000
0x7fffffffe808:    0x00005555555551d4    0x00007fffffffe850
0x7fffffffe818:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe7e0` becomes `0x7fffffffe7e8`.
- **Registers:**  `rbx` was `0x1f` and is now `0x0`. `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7e8`. `rip` was `0x55555555526c` and is now `0x55555555526d`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7e0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 73, line 174: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555526d <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe918     140737488349464        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
0x7fffffffe810:    0x00007fffffffe850    0x00007ffff7fe2d46
0x7fffffffe820:    0x0000000000000000    0x260078562274290a
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7f0`. `rip` was `0x55555555526d` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7e8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+74
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 59 of 73, line 146: `je .main_Lost`

*then the game is over*

```text
(gdb) x/i $rip
=> 0x55555555521e <main.main_Next+11>:    je     0x555555555248 <main.main_Lost>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e128e0     140737352116448        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555220     <main.main_Compare>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555521e` and is now `0x555555555220`. The instruction is 2 bytes long (`74 28`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 73, line 148: `lea rdi, [Text_Low]`

*expect that it is too low*

```text
(gdb) x/i $rip
=> 0x555555555220 <main.main_Compare>:    lea    rdi,[rip+0x2e31]        # 0x555555558058
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555227     <main.main_Compare+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558058` goes into `rdi`. This is the address of `Text_Low`.
- **Registers:**  `rdi` was `0x7ffff7e128e0` and is now `0x555555558058`. `rip` was `0x555555555220` and is now `0x555555555227`. The instruction is 7 bytes long (`48 8d 3d 31 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 73, line 149: `cmp [Guess], ebx`

*compare with the secret number*

```text
(gdb) x/i $rip
=> 0x555555555227 <main.main_Compare+7>:    cmp    DWORD PTR [rip+0x2e6f],ebx        # 0x55555555809c
(gdb) x/4xb 0x55555555809c
0x55555555809c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555522d     <main.main_Compare+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
(gdb) x/4xb 0x55555555809c
0x55555555809c:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555809c`. That is the place that we call `Text_Lost+29`. `cmp` compares the memory at `[Guess]`, which holds `0`, with `ebx`, which holds 72 (in hex `0x48`). Secretly it subtracts: 0 − 72 = -72. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555227` and is now `0x55555555522d`. The instruction is 6 bytes long (`39 1d 6f 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555809c` (`Text_Lost+29`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 62 of 73, line 150: `je .main_Won`

*branch if both are equal*

```text
(gdb) x/i $rip
=> 0x55555555522d <main.main_Compare+13>:    je     0x555555555253 <main.main_Won>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555522f     <main.main_Compare+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555522d` and is now `0x55555555522f`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 73, line 151: `jl .main_Hint`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x55555555522f <main.main_Compare+15>:    jl     0x555555555238 <main.main_Hint>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555238     <main.main_Hint>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Hint`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555522f` and is now `0x555555555238`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 73, line 154: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555238 <main.main_Hint>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x48               72                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555523a     <main.main_Hint+2>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555238` and is now `0x55555555523a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 73, line 155: `call printf wrt ..plt`

*show the hint*

```text
(gdb) x/i $rip
=> 0x55555555523a <main.main_Hint+2>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                    * r9  0x4                4                      cs     0x33               51
  rbx 0x48               72                   * r10 0x555555558058     93824992247896         ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555523f     <main.main_Hint+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rcx` was `0x7ffff7e10ee0` and is now `0x0`. `rdx` was `0x150` and is now `0x0`. `rsi` was `0x55555555a020` and is now `0x7fffffffe621`. `rdi` was `0x555555558058` and is now `0x7fffffffe5f0`. `r9` was `0xffffffff` and is now `0x4`. `r10` was `0xffffffffffffffb0` and is now `0x555555558058`. `rip` was `0x55555555523a` and is now `0x55555555523f`. The instruction is 5 bytes long (`e8 f1 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 73, line 156: `inc r12d`

*go to the next try*

```text
(gdb) x/i $rip
=> 0x55555555523f <main.main_Hint+7>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x4                4                      cs     0x33               51
  rbx 0x48               72                     r10 0x555555558058     93824992247896         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555242     <main.main_Hint+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x55555555523f` and is now `0x555555555242`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 73, line 157: `cmp r12d, TRIES`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x555555555242 <main.main_Hint+10>:    cmp    r12d,0x7
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x4                4                      cs     0x33               51
  rbx 0x48               72                     r10 0x555555558058     93824992247896         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555246     <main.main_Hint+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `7`. Secretly it subtracts: 2 − 7 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555242` and is now `0x555555555246`. The instruction is 4 bytes long (`41 83 fc 07`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 73, line 158: `jle .main_Next`

*repeat until all are used*

```text
(gdb) x/i $rip
=> 0x555555555246 <main.main_Hint+14>:    jle    0x555555555213 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x4                4                      cs     0x33               51
  rbx 0x48               72                     r10 0x555555558058     93824992247896         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555213     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555246` and is now `0x555555555213`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+74
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+89
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 69 of 73, line 150: `je .main_Won`

*branch if both are equal*

```text
(gdb) x/i $rip
=> 0x55555555522d <main.main_Compare+13>:    je     0x555555555253 <main.main_Won>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x30               48                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555253     <main.main_Won>     gs_base 0x0                0
  r8  0x0                0                    * eflags 0x102c3            [ CF ZF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Won`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555522d` and is now `0x555555555253`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 73, line 164: `lea rdi, [Text_Won]`

*load address of the good line*

```text
(gdb) x/i $rip
=> 0x555555555253 <main.main_Won>:    lea    rdi,[rip+0x2e13]        # 0x55555555806d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x30               48                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x55555555806d     93824992247917         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555525a     <main.main_Won+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x102c3            [ CF ZF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555806d` goes into `rdi`. This is the address of `Text_Won`.
- **Registers:**  `rdi` was `0x555555558058` and is now `0x55555555806d`. `rip` was `0x555555555253` and is now `0x55555555525a`. The instruction is 7 bytes long (`48 8d 3d 13 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 73, line 165: `mov esi, r12d`

*load the number of tries*

```text
(gdb) x/i $rip
=> 0x55555555525a <main.main_Won+7>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x30               48                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555806d     93824992247917         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x55555555525d     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x102c3            [ CF ZF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `1`. Before, `esi` held `0x5555a020`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555555a020` and is now `0x1`. `rip` was `0x55555555525a` and is now `0x55555555525d`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=1` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+74
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+91
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 72 of 73, line 151: `jl .main_Hint`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x55555555522f <main.main_Compare+15>:    jl     0x555555555238 <main.main_Hint>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x33               51                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558058     93824992247896         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555231     <main.main_Compare+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555522f` and is now `0x555555555231`. The instruction is 2 bytes long (`7c 07`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 73, line 152: `lea rdi, [Text_High]`

*it is too high*

```text
(gdb) x/i $rip
=> 0x555555555231 <main.main_Compare+17>:    lea    rdi,[rip+0x2e2a]        # 0x555555558062
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xffffffff         4294967295             cs     0x33               51
  rbx 0x33               51                     r10 0xffffffffffffffb0 -80                    ss     0x2b               43
  rcx 0x7ffff7e10ee0     140737352109792        r11 0x0                0                      ds     0x0                0
  rdx 0x150              336                    r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558062     93824992247906         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe890     0x7fffffffe890         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555555238     <main.main_Hint>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007fffffffe918
0x7fffffffe7e0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe7f0:    0x00007fffffffe8d0    0x00007fffffffe918
0x7fffffffe800:    0x00000001f7fc0000    0x00005555555551d4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558062` goes into `rdi`. This is the address of `Text_High`.
- **Registers:**  `rdi` was `0x555555558058` and is now `0x555555558062`. `rip` was `0x555555555231` and is now `0x555555555238`. The instruction is 7 bytes long (`48 8d 3d 2a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `dice.asm`: the source code

```nasm
;
; FILE: dice.asm
;
; DESCRIPTION:
; Throws a die ten times.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SIDES                         equ 6                             ; sides of the die

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Seed:
  dd        1                                                   ; where the row of numbers begins
Text:
  db        "%d ", 0                                            ; one throw
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives a number that looks like chance.
;
; @details The next number is calculated from the last one.
;
; @param   edi  how many different numbers
; @retval  eax  a number from 0 to that count minus 1
;
Random:
.Random_Next:
  mov       ecx, edi                                            ; keep the count
  imul      eax, [Seed], 1103515245                             ; mix the bits
  add       eax, 12345                                          ; and move them
  mov       [Seed], eax                                         ; keep it for the next time
.Random_Cut:
  shr       eax, 16                                             ; the upper bits are better mixed
  xor       edx, edx                                            ; clear the upper half
  div       ecx                                                 ; edx is the remainder
  mov       eax, edx                                            ; give it back
  ret                                                           ; return to caller

;
; @brief   Shows ten throws.
;
; @details The row is the same each time, because the seed is the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 10                                             ; ten throws
.main_Next:
  mov       edi, SIDES                                          ; load the number of sides
  call      Random                                              ; throw the die
  inc       eax                                                 ; from 1 to 6, not from 0 to 5
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, eax                                            ; load the throw
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  dec       ebx                                                 ; one throw less
  jnz       .main_Next                                          ; repeat for all throws
  lea       rdi, [Text_End]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 18       | `SIDES equ 6`                                             | It gives a number a name: `SIDES` means `6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Seed:`                                                   | A name for the memory that follows. In the code, `Seed` is the address of its first byte, and `[Seed]` is what lies there. |
| 26       | `dd 1`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Text_End:`                                               | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 30       | `db 10, 0`                                                | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `Random:`                                                 | The function `Random` begins here. What it does: Gives a number that looks like chance. |
| 47       | `.Random_Next:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Next`. |
| 48       | `mov ecx, edi`                                            | It copies the number in `edi` into `ecx`. `edi` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `imul eax, [Seed], 1103515245`                            | It multiplies the number in memory at the place that is called `Seed` by 1103515245 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 50       | `add eax, 12345`                                          | It adds the number 12345 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 51       | `mov [Seed], eax`                                         | It copies the number in `eax` into the memory at the place that is called `Seed` (4 bytes). The old number there is gone. No flag changes. |
| 52       | `.Random_Cut:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Random_Cut`. |
| 53       | `shr eax, 16`                                             | It moves all bits of `eax` 16 places to the right. Zeros come in at the left. That is the same as dividing by 65536, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 54       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 55       | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 56       | `mov eax, edx`                                            | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 57       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `main:`                                                   | The function `main` begins here. What it does: Shows ten throws. |
| 68       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 69       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `mov ebx, 10`                                             | It puts the number 10 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 71       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 72       | `mov edi, SIDES`                                          | It puts the number `SIDES` (that is 6) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 73       | `call Random`                                             | It calls the function `Random`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Random`. When `Random` is done, its `ret` comes back to the next line. What `Random` does: Gives a number that looks like chance. |
| 74       | `inc eax`                                                 | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 75       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `dec ebx`                                                 | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 80       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 81       | `lea rdi, [Text_End]`                                     | It works out the address of `Text_End` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 83       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 84       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 85       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 86       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 87       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 93       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `dice` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK043
$ nasm -f elf64 dice.asm
$ gcc dice.o -o dice
$ gdb -q ./dice
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555161 in main ()
(gdb) x/i $rip
=> 0x555555555161 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 43 dice
```

#### Step 1 of 188, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555161 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555161` and is now `0x555555555162`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 188, line 70: `mov ebx, 10`

*ten throws*

```text
(gdb) x/i $rip
=> 0x555555555162 <main+1>:    mov    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xa`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`bb 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 188, line 72: `mov edi, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `6` into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x6`. `rip` was `0x555555555167` and is now `0x55555555516c`. The instruction is 5 bytes long (`bf 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 188, line 73: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    call   0x555555555140 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Random.Random_Next>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 5 of 188, line 48: `mov ecx, edi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555140 <Random.Random_Next>:    mov    ecx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
* rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ecx`. The number is `6`. Before, `ecx` held `0x55557dc0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x6`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 188, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x555555555142 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x2ec4],0x41c64e6d        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x41c64e6d         1103515245             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514c     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It multiplies with a sign: 1 × 0x41c64e6d = 0x41c64e6d. The result goes into `eax`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x41c64e6d`. `rip` was `0x555555555142` and is now `0x55555555514c`. The instruction is 10 bytes long (`69 05 c4 2e 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Seed`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 7 of 188, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x55555555514c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x41c67ea6         1103527590             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555151     <Random.Random_Next…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `0x41c64e6d`. The processor calculates 0x41c64e6d + 12345 = 0x41c67ea6 and puts the result into `eax`.
- **Registers:**  `rax` was `0x41c64e6d` and is now `0x41c67ea6`. `rip` was `0x55555555514c` and is now `0x555555555151`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 188, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x555555555151 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x2eb9],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41c67ea6         1103527590             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555157     <Random.Random_Cut>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x41c67ea6`. Before, the memory at `[Seed]` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555157`. The instruction is 6 bytes long (`89 05 b9 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `01 00 00 00` and are now `a6 7e c6 41`. The lowest byte stands first. As a number that is `0x41c67ea6`.

#### Step 9 of 188, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x555555555157 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x41c6             16838                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515a     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0100 0001 1100 0110 0111 1110 1010 0110 before = 0x41c67ea60000 0000 0000 0000 0100 0001 1100 0110 after = 16838`
- **Registers:**  `rax` was `0x41c67ea6` and is now `0x41c6`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 188, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555515a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x41c6             16838                  r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515c     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffeb08` (with a sign that is -5368).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x0`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 188, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x55555555515c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0xaf6              2806                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515e     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 16838. It is divided by `ecx`, which is 6. Division gives two results: 16838 : 6 = 2806, remainder 2. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x41c6` and is now `0xaf6`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 188, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x55555555515e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `2`. Before, `eax` held 2806 (in hex `0xaf6`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xaf6` and is now `0x2`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 188, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555160 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 188, line 74: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555173     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rax` was `0x2` and is now `0x3`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 188, line 75: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+12>:    lea    rdi,[rip+0x2e9a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x6` and is now `0x555555558014`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 188, line 76: `mov esi, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Next+19>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Next+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `3`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x3`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 188, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xa                10                     r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Next+23>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 188, line 78: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+23>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                    * r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                   * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555183     <main.main_Next+28>   gs_base 0x0                0
* r8  0x2                2                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2`. `rcx` was `0x6` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe810`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x2`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555517e` and is now `0x555555555183`. The instruction is 5 bytes long (`e8 ad fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 188, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Next+28>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
* rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+30>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `rbx` was `0xa` and is now `0x9`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 188, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+30>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 188, line 72: `mov edi, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `6` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x6`. `rip` was `0x555555555167` and is now `0x55555555516c`. The instruction is 5 bytes long (`bf 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 188, line 73: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    call   0x555555555140 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Random.Random_Next>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 23 of 188, line 48: `mov ecx, edi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555140 <Random.Random_Next>:    mov    ecx,edi
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <Random.Random_Next…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ecx`. The number is `6`. Before, `ecx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x6`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 188, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x555555555142 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x2ec4],0x41c64e6d        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41
(gdb) stepi
(gdb) info registers
* rax 0x967e80ae         2524872878             r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514c     <Random.Random_Next…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10a83            [ CF SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It multiplies with a sign: 0x41c67ea6 × 0x41c64e6d = 0x967e80ae. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x967e80ae`. `rip` was `0x555555555142` and is now `0x55555555514c`. The instruction is 10 bytes long (`69 05 c4 2e 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558010` (`Seed`): `a6 7e c6 41`. The lowest byte stands first. Reading does not change them. As a number that is `0x41c67ea6`.

#### Step 25 of 188, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x55555555514c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x967eb0e7         2524885223             r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555151     <Random.Random_Next…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `0x967e80ae`. The processor calculates 0x967e80ae + 12345 = 0x967eb0e7 and puts the result into `eax`.
- **Registers:**  `rax` was `0x967e80ae` and is now `0x967eb0e7`. `rip` was `0x55555555514c` and is now `0x555555555151`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 26 of 188, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x555555555151 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x2eb9],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xa6    0x7e    0xc6    0x41
(gdb) stepi
(gdb) info registers
  rax 0x967eb0e7         2524885223             r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555157     <Random.Random_Cut>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0x967eb0e7`. Before, the memory at `[Seed]` held `0x41c67ea6`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555157`. The instruction is 6 bytes long (`89 05 b9 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `a6 7e c6 41` and are now `e7 b0 7e 96`. The lowest byte stands first. As a number that is `0x967eb0e7`.

#### Step 27 of 188, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x555555555157 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x967e             38526                  r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515a     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1001 0110 0111 1110 1011 0000 1110 0111 before = 0x967eb0e70000 0000 0000 0000 1001 0110 0111 1110 after = 38526`
- **Registers:**  `rax` was `0x967eb0e7` and is now `0x967e`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 188, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555515a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x967e             38526                  r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515c     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 188, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x55555555515c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x1915             6421                   r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515e     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 38526. It is divided by `ecx`, which is 6. Division gives two results: 38526 : 6 = 6421, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x967e` and is now `0x1915`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 188, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x55555555515e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `0`. Before, `eax` held 6421 (in hex `0x1915`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1915` and is now `0x0`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 188, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555160 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+10>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 188, line 74: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555173     <main.main_Next+12>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 188, line 75: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+12>:    lea    rdi,[rip+0x2e9a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x6` and is now `0x555555558014`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 188, line 76: `mov esi, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Next+19>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Next+21>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `1`. Before, `esi` held `0xffffe810` (with a sign that is -6128). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0x1`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 188, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x6                6                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Next+23>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 188, line 78: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+23>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555183     <main.main_Next+28>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2`. `rcx` was `0x6` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x2` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555183`. The instruction is 5 bytes long (`e8 ad fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 188, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Next+28>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
* rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `rbx` was `0x9` and is now `0x8`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 188, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+30>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 188, line 72: `mov edi, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `6` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x6`. `rip` was `0x555555555167` and is now `0x55555555516c`. The instruction is 5 bytes long (`bf 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 188, line 73: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    call   0x555555555140 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Random.Random_Next>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 41 of 188, line 48: `mov ecx, edi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555140 <Random.Random_Next>:    mov    ecx,edi
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
* rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ecx`. The number is `6`. Before, `ecx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x6`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 188, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x555555555142 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x2ec4],0x41c64e6d        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96
(gdb) stepi
(gdb) info registers
* rax 0x2781b45b         662811739              r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514c     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10a03            [ CF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It multiplies with a sign: 0x967eb0e7 × 0x41c64e6d = 662811739. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x2781b45b`. `rip` was `0x555555555142` and is now `0x55555555514c`. The instruction is 10 bytes long (`69 05 c4 2e 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558010` (`Seed`): `e7 b0 7e 96`. The lowest byte stands first. Reading does not change them. As a number that is `0x967eb0e7`.

#### Step 43 of 188, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x55555555514c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0x2781e494         662824084              r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555151     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held 662811739 (in hex `0x2781b45b`). The processor calculates 662811739 + 12345 = 662824084 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2781b45b` and is now `0x2781e494`. `rip` was `0x55555555514c` and is now `0x555555555151`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 44 of 188, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x555555555151 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x2eb9],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe7    0xb0    0x7e    0x96
(gdb) stepi
(gdb) info registers
  rax 0x2781e494         662824084              r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555157     <Random.Random_Cut>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is 662824084 (in hex `0x2781e494`). Before, the memory at `[Seed]` held `0x967eb0e7`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555157`. The instruction is 6 bytes long (`89 05 b9 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `e7 b0 7e 96` and are now `94 e4 81 27`. The lowest byte stands first. As a number that is 662824084 (in hex `0x2781e494`).

#### Step 45 of 188, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x555555555157 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x2781             10113                  r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515a     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0010 0111 1000 0001 1110 0100 1001 0100 before = 6628240840000 0000 0000 0000 0010 0111 1000 0001 after = 10113`
- **Registers:**  `rax` was `0x2781e494` and is now `0x2781`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 188, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555515a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x2781             10113                  r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515c     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 188, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x55555555515c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x695              1685                   r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515e     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 10113. It is divided by `ecx`, which is 6. Division gives two results: 10113 : 6 = 1685, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x2781` and is now `0x695`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 188, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x55555555515e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `3`. Before, `eax` held 1685 (in hex `0x695`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x695` and is now `0x3`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 188, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555160 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 188, line 74: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555173     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 188, line 75: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+12>:    lea    rdi,[rip+0x2e9a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x6` and is now `0x555555558014`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 188, line 76: `mov esi, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Next+19>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `4`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x4`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 188, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `4`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 188, line 78: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+23>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555183     <main.main_Next+28>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `2`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x2`. `rcx` was `0x6` and is now `0x0`. `rdx` was `0x3` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517e` and is now `0x555555555183`. The instruction is 5 bytes long (`e8 ad fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 188, line 79: `dec ebx`

*one throw less*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Next+28>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
* rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `rbx` was `0x8` and is now `0x7`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 188, line 80: `jnz .main_Next`

*repeat for all throws*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+30>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 188, line 72: `mov edi, SIDES`

*load the number of sides*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,0x6
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `6` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x6`. `rip` was `0x555555555167` and is now `0x55555555516c`. The instruction is 5 bytes long (`bf 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 188, line 73: `call Random`

*throw the die*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    call   0x555555555140 <Random.Random_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Random.Random_Next>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555171`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Random`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555516c` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `71 51 55 55 55 55 00 00`. As a number that is `0x555555555171`.

#### Step 59 of 188, line 48: `mov ecx, edi`

*keep the count*

```text
(gdb) x/i $rip
=> 0x555555555140 <Random.Random_Next>:    mov    ecx,edi
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
* rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ecx`. The number is `6`. Before, `ecx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x6`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 188, line 49: `imul eax, [Seed], 1103515245`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x555555555142 <Random.Random_Next+2>:    imul   eax,DWORD PTR [rip+0x2ec4],0x41c64e6d        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27
(gdb) stepi
(gdb) info registers
* rax 0xc46b6b04         3295374084             r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514c     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10a83            [ CF SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It multiplies with a sign: 662824084 × 0x41c64e6d = -999593212. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0xc46b6b04`. `rip` was `0x555555555142` and is now `0x55555555514c`. The instruction is 10 bytes long (`69 05 c4 2e 00 00 6d 4e c6 41`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558010` (`Seed`): `94 e4 81 27`. The lowest byte stands first. Reading does not change them. As a number that is 662824084 (in hex `0x2781e494`).

#### Step 61 of 188, line 50: `add eax, 12345`

*and move them*

```text
(gdb) x/i $rip
=> 0x55555555514c <Random.Random_Next+12>:    add    eax,0x3039
(gdb) stepi
(gdb) info registers
* rax 0xc46b9b3d         3295386429             r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555151     <Random.Random_Next…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `0xc46b6b04` (with a sign that is -999593212). The processor calculates -999593212 + 12345 = -999580867 and puts the result into `eax`.
- **Registers:**  `rax` was `0xc46b6b04` and is now `0xc46b9b3d`. `rip` was `0x55555555514c` and is now `0x555555555151`. The instruction is 5 bytes long (`05 39 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 62 of 188, line 51: `mov [Seed], eax`

*keep it for the next time*

```text
(gdb) x/i $rip
=> 0x555555555151 <Random.Random_Next+17>:    mov    DWORD PTR [rip+0x2eb9],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x94    0xe4    0x81    0x27
(gdb) stepi
(gdb) info registers
  rax 0xc46b9b3d         3295386429             r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555157     <Random.Random_Cut>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/4xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Seed`. It copies 4 bytes from `eax` into the memory at `[Seed]`. The number is `0xc46b9b3d` (with a sign that is -999580867). Before, the memory at `[Seed]` held `0x2781e494`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555157`. The instruction is 6 bytes long (`89 05 b9 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Seed`) were `94 e4 81 27` and are now `3d 9b 6b c4`. The lowest byte stands first. As a number that is `0xc46b9b3d` (with a sign that is -999580867).

#### Step 63 of 188, line 53: `shr eax, 16`

*the upper bits are better mixed*

```text
(gdb) x/i $rip
=> 0x555555555157 <Random.Random_Cut>:    shr    eax,0x10
(gdb) stepi
(gdb) info registers
* rax 0xc46b             50283                  r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515a     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It moves all bits of `eax` 16 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0100 0110 1011 1001 1011 0011 1101 before = -9995808670000 0000 0000 0000 1100 0100 0110 1011 after = 50283`
- **Registers:**  `rax` was `0xc46b9b3d` and is now `0xc46b`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`c1 e8 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 188, line 54: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555515a <Random.Random_Cut+3>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xc46b             50283                  r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515c     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 188, line 55: `div ecx`

*edx is the remainder*

```text
(gdb) x/i $rip
=> 0x55555555515c <Random.Random_Cut+5>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x20bc             8380                   r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515e     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 50283. It is divided by `ecx`, which is 6. Division gives two results: 50283 : 6 = 8380, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0xc46b` and is now `0x20bc`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 188, line 56: `mov eax, edx`

*give it back*

```text
(gdb) x/i $rip
=> 0x55555555515e <Random.Random_Cut+7>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555160     <Random.Random_Cut+…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555171    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555161    0x00007fffffffea30
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `3`. Before, `eax` held 8380 (in hex `0x20bc`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x20bc` and is now `0x3`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 188, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555160 <Random.Random_Cut+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555171`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555171`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `71 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 68 of 188, line 74: `inc eax`

*from 1 to 6, not from 0 to 5*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+10>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x6                6                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555173     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 188, line 75: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+12>:    lea    rdi,[rip+0x2e9a]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x6` and is now `0x555555558014`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 3d 9a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 188, line 76: `mov esi, eax`

*load the throw*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Next+19>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x6                6                      r11 0x0                0                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555161
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x3d    0x9b    0x6b    0xc4    0x25    0x64    0x20    0x00
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `4`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x4`. `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 70 of the 188 steps of `dice`.** You find all of them in the extra book [31-guess.pdf](../textbook/steps/31-guess.pdf).

---

## More Programs

The extra book [31-guess.pdf](../textbook/steps/31-guess.pdf) shows the steps of the other programs of this chapter, too: `again` (303), `chance` (60), `reverse` (195), `rounds` (260), `warm` (170).

[Back to Week 43](WEEK043.md)
