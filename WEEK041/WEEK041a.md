# Week 41a: Every Line and Every Step in GDB

This is the second notebook of [Week 41](WEEK041.md), *Input from the Keyboard: scanf, Lines of Text and Checking the Player*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `double.asm`: the source code

```nasm
;
; FILE: double.asm
;
; DESCRIPTION:
; Reads a number and doubles it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern scanf                                                    ; reads and understands input

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "A number, please: ", 0                             ; question
Format:
  db        "%d", 0                                             ; what scanf should look for
Text_Answer:
  db        "Twice as much is %d", 10, 0                        ; answer
Text_Wrong:
  db        "That is not a number.", 10, 0                      ; line for nonsense

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Number:
  resd      1                                                   ; the number that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for a number and shows its double.
;
; @details scanf gives back how many numbers it understood.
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
  lea       rsi, [Number]                                       ; load address of the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      scanf wrt ..plt                                     ; wait for the number
.main_Check:
  cmp       eax, 1                                              ; was one number understood?
  jne       .main_Wrong                                         ; no, complain
.main_Answer:
  mov       esi, [Number]                                       ; load the number
  add       esi, esi                                            ; double it
  lea       rdi, [Text_Answer]                                  ; load address of the answer
  jmp       .main_Show                                          ; skip the other part
.main_Wrong:
  lea       rdi, [Text_Wrong]                                   ; load address of the bad line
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
| 23       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Text_Ask:`                                               | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 25       | `db "A number, please: ", 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Format:`                                                 | A name for the memory that follows. In the code, `Format` is the address of its first byte, and `[Format]` is what lies there. |
| 27       | `db "%d", 0`                                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Text_Answer:`                                            | A name for the memory that follows. In the code, `Text_Answer` is the address of its first byte, and `[Text_Answer]` is what lies there. |
| 29       | `db "Twice as much is %d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Text_Wrong:`                                             | A name for the memory that follows. In the code, `Text_Wrong` is the address of its first byte, and `[Text_Wrong]` is what lies there. |
| 31       | `db "That is not a number.", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Number:`                                                 | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 39       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Asks for a number and shows its double. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 58       | `.main_Ask:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 59       | `lea rdi, [Text_Ask]`                                     | It works out the address of `Text_Ask` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 61       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `lea rdi, [Format]`                                       | It works out the address of `Format` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `lea rsi, [Number]`                                       | It works out the address of `Number` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 65       | `call scanf wrt ..plt`                                    | It calls the function `scanf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `scanf`. When `scanf` is done, its `ret` comes back to the next line. What `scanf` does: reads and understands input. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `.main_Check:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Check`. |
| 67       | `cmp eax, 1`                                              | It compares the number in `eax` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 68       | `jne .main_Wrong`                                         | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Wrong`. If no, it simply goes on with the next line. |
| 69       | `.main_Answer:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Answer`. |
| 70       | `mov esi, [Number]`                                       | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 71       | `add esi, esi`                                            | It adds the number in `esi` to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 72       | `lea rdi, [Text_Answer]`                                  | It works out the address of `Text_Answer` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 74       | `.main_Wrong:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Wrong`. |
| 75       | `lea rdi, [Text_Wrong]`                                   | It works out the address of `Text_Wrong` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 80       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `double` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK041
$ nasm -f elf64 double.asm
$ gcc double.o -o double
$ gdb -q ./double
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < double.in
Breakpoint 1, 0x0000555555555150 in main ()
(gdb) x/i $rip
=> 0x555555555150 <main>:    sub    rsp,0x8
```

This program waits for the keyboard. For the book we typed this, one after the other: `21`. It stands in the file `double.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 41 double
```

#### Step 1 of 21, line 57: `sub rsp, 8`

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
```

- **What:** `rsp` held `0x7fffffffe8d8`. The processor calculates 0x7fffffffe8d8 − 8 = 0x7fffffffe8d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8d8` and is now `0x7fffffffe8d0`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 21, line 59: `lea rdi, [Text_Ask]`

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
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Ask`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 21, line 60: `xor eax, eax`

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
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555515b` and is now `0x55555555515d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Ask+9>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x12               18                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555162     <main.main_Ask+14>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffea18` and is now `0x0`. `rsi` was `0x7fffffffea08` and is now `0x1`. `rdi` was `0x555555558010` and is now `0x7fffffffe6f0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555515d` and is now `0x555555555162`. The instruction is 5 bytes long (`e8 ce fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 21, line 62: `lea rdi, [Format]`

*load address of the format*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Ask+14>:    lea    rdi,[rip+0x2eba]        # 0x555555558023
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555169     <main.main_Ask+21>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558023` goes into `rdi`. This is the address of `Format`.
- **Registers:**  `rdi` was `0x7fffffffe6f0` and is now `0x555555558023`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 63: `lea rsi, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Ask+21>:    lea    rsi,[rip+0x2ee8]        # 0x555555558058
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x555555558058     93824992247896         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555170     <main.main_Ask+28>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558058` goes into `rsi`. This is the address of `Text_Wrong+29`.
- **Registers:**  `rsi` was `0x1` and is now `0x555555558058`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 35 e8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 64: `xor eax, eax`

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
  rsi 0x555555558058     93824992247896         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555172     <main.main_Ask+30>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 65: `call scanf wrt ..plt`

*wait for the number*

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
* rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555177     <main.main_Check>   gs_base 0x0                0
* r8  0x2                2                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `scanf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rsi` was `0x555555558058` and is now `0x15`. `rdi` was `0x555555558023` and is now `0x7fffffffe390`. `r8` was `0x20` and is now `0x2`. `r9` was `0x0` and is now `0x7fffffffe390`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555177`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 21, line 67: `cmp eax, 1`

*was one number understood?*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Check>:    cmp    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555517a     <main.main_Check+3>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`83 f8 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 68: `jne .main_Wrong`

*no, complain*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Check+3>:    jne    0x55555555518d <main.main_Wrong>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555517c     <main.main_Answer>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555517a` and is now `0x55555555517c`. The instruction is 2 bytes long (`75 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 70: `mov esi, [Number]`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Answer>:    mov    esi,DWORD PTR [rip+0x2ed6]        # 0x555555558058
(gdb) x/4xb 0x555555558058
0x555555558058:    0x15    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555182     <main.main_Answer+6>   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558058
0x555555558058:    0x15    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558058`. That is the place that we call `Text_Wrong+29`. It copies 4 bytes from the memory at `[Number]` into `esi`. The number is 21 (in hex `0x15`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[Number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555517c` and is now `0x555555555182`. The instruction is 6 bytes long (`8b 35 d6 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558058` (`Text_Wrong+29`): `15 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 21 (in hex `0x15`).

#### Step 12 of 21, line 71: `add esi, esi`

*double it*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Answer+6>:    add    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555184     <main.main_Answer+8>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `esi` held 21 (in hex `0x15`). `esi` holds 21 (in hex `0x15`). The processor calculates 21 + 21 = 42 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x15` and is now `0x2a`. `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`01 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 21, line 72: `lea rdi, [Text_Answer]`

*load address of the answer*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Answer+8>:    lea    rdi,[rip+0x2e9b]        # 0x555555558026
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555518b     <main.main_Answer+1…   gs_base 0x0                0
  r8  0x2                2                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558026` goes into `rdi`. This is the address of `Text_Answer`.
- **Registers:**  `rdi` was `0x7fffffffe390` and is now `0x555555558026`. `rip` was `0x555555555184` and is now `0x55555555518b`. The instruction is 7 bytes long (`48 8d 3d 9b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 21, line 73: `jmp .main_Show`

*skip the other part*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Answer+15>:    jmp    0x555555555194 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555194     <main.main_Show>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555518b` and is now `0x555555555194`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Show>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555196     <main.main_Show+2>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 78: `call printf wrt ..plt`

*show the chosen line*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+2>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555519b
(gdb) continue
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
* rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555519b     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rsi` was `0x2a` and is now `0x7fffffffe721`. `rdi` was `0x555555558026` and is now `0x7fffffffe6f0`. `r8` was `0x2` and is now `0x0`. `r9` was `0x7fffffffe390` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x555555555196` and is now `0x55555555519b`. The instruction is 5 bytes long (`e8 95 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 21, line 80: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555519b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x55555555519b` and is now `0x55555555519d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8d8     0x7fffffffe8d8       * rip    0x5555555551a1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d8:    0x00007ffff7c2a601    0x00007fffffffe9c0
0x7fffffffe8e8:    0x00007fffffffea08    0x00000001f7fc0000
0x7fffffffe8f8:    0x0000555555555150    0x00007fffffffe940
0x7fffffffe908:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe8d0`. The processor calculates 0x7fffffffe8d0 + 8 = 0x7fffffffe8d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8d0` and is now `0x7fffffffe8d8`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 19 of 21, line 82: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x7fffffffe721     140737488348961        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6f0     140737488348912        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
0x7fffffffe910:    0x0000000000000000    0x20eb95dd582cf186
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8d8` and is now `0x7fffffffe8e0`. `rip` was `0x5555555551a1` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8d8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+42
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 20 of 21, line 68: `jne .main_Wrong`

*no, complain*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Check+3>:    jne    0x55555555518d <main.main_Wrong>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe390     140737488348048        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x55555555518d     <main.main_Wrong>   gs_base 0x0                0
  r8  0x2                2                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Wrong`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555517a` and is now `0x55555555518d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 21, line 75: `lea rdi, [Text_Wrong]`

*load address of the bad line*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Wrong>:    lea    rdi,[rip+0x2ea7]        # 0x55555555803b
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7fffffffe390     140737488348048        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea08     140737488349704        es     0x0                0
  rsi 0x15               21                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803b     93824992247867         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe980     0x7fffffffe980         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8d0     0x7fffffffe8d0       * rip    0x555555555194     <main.main_Show>    gs_base 0x0                0
  r8  0x2                2                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8d0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8e0:    0x00007fffffffe9c0    0x00007fffffffea08
0x7fffffffe8f0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe900:    0x00007fffffffe940    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803b` goes into `rdi`. This is the address of `Text_Wrong`.
- **Registers:**  `rdi` was `0x7fffffffe390` and is now `0x55555555803b`. `rip` was `0x55555555518d` and is now `0x555555555194`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `digits.asm`: the source code

```nasm
;
; FILE: digits.asm
;
; DESCRIPTION:
; Turns text into a number by hand.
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
Input:
  db        "507 keys", 0                                       ; pretend that somebody typed this
Text:
  db        "%d", 10, 0                                         ; line for the number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns digits into a number.
;
; @details It stops at the first letter that is no digit.
;
; @param   rdi  address of the text
; @retval  eax  the number
;
To_Number:
.To_Number_Start:
  xor       eax, eax                                            ; begin with 0
.To_Number_Next:
  movzx     r10d, byte [rdi]                                    ; load one letter
  sub       r10d, '0'                                           ; turn it into a digit
  cmp       r10d, 9                                             ; is it a digit?
  ja        .To_Number_Done                                     ; no, stop
  imul      eax, eax, 10                                        ; move all digits to the left
  add       eax, r10d                                           ; add the new one
  inc       rdi                                                 ; go to the next letter
  jmp       .To_Number_Next                                     ; go on
.To_Number_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number at the start of a text.
;
; @details One more proves that it is a real number now.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Input]                                        ; load address of the text
  call      To_Number                                           ; turn it into a number
  inc       eax                                                 ; one more
.main_Show:
  mov       esi, eax                                            ; load the number
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Input:`                                                  | A name for the memory that follows. In the code, `Input` is the address of its first byte, and `[Input]` is what lies there. |
| 24       | `db "507 keys", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d", 10, 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `To_Number:`                                              | The function `To_Number` begins here. What it does: Turns digits into a number. |
| 43       | `.To_Number_Start:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Start`. |
| 44       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 45       | `.To_Number_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Next`. |
| 46       | `movzx r10d, byte [rdi]`                                  | It copies the number in memory at the address in `rdi` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 47       | `sub r10d, '0'`                                           | It subtracts the letter 0 (code 48) from `r10d` (4 bytes). The difference stays in `r10d`. Writing to `r10d` sets the upper half of `r10` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 48       | `cmp r10d, 9`                                             | It compares the number in `r10d` (4 bytes) with the number 9. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `ja .To_Number_Done`                                      | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.To_Number_Done`. If no, it simply goes on with the next line. |
| 50       | `imul eax, eax, 10`                                       | It multiplies the number in `eax` by 10 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 51       | `add eax, r10d`                                           | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 52       | `inc rdi`                                                 | It adds 1 to `rdi` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `jmp .To_Number_Next`                                     | It jumps to `.To_Number_Next`, always, without a question. The program goes on there. No flag changes. |
| 54       | `.To_Number_Done:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.To_Number_Done`. |
| 55       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `main:`                                                   | The function `main` begins here. What it does: Shows the number at the start of a text. |
| 66       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 67       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 68       | `lea rdi, [Input]`                                        | It works out the address of `Input` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call To_Number`                                          | It calls the function `To_Number`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `To_Number`. When `To_Number` is done, its `ret` comes back to the next line. What `To_Number` does: Turns digits into a number. |
| 70       | `inc eax`                                                 | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 71       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 72       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 73       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 85       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `digits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK041
$ nasm -f elf64 digits.asm
$ gcc digits.o -o digits
$ gdb -q ./digits
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515c in main ()
(gdb) x/i $rip
=> 0x55555555515c <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 41 digits
```

#### Step 1 of 41, line 67: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555515c <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555515c` and is now `0x555555555160`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 41, line 68: `lea rdi, [Input]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555160 <main+4>:    lea    rdi,[rip+0x2ea9]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Input`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555160` and is now `0x555555555167`. The instruction is 7 bytes long (`48 8d 3d a9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 41, line 69: `call To_Number`

*turn it into a number*

```text
(gdb) x/i $rip
=> 0x555555555167 <main+11>:    call   0x555555555140 <To_Number.To_Number_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555516c`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `To_Number`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555167` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `6c 51 55 55 55 55 00 00`. As a number that is `0x55555555516c`.

#### Step 4 of 41, line 44: `xor eax, eax`

*begin with 0*

```text
(gdb) x/i $rip
=> 0x555555555140 <To_Number.To_Number_Start>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 41, line 46: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555142 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x35
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x35               53                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/1xb 0x555555558010
0x555555558010:    0x35
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Input`. It takes the small number 53 (in hex `0x35`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 53 (in hex `0x35`).
- **Registers:**  `r10` was `0x0` and is now `0x35`. `rip` was `0x555555555142` and is now `0x555555555146`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Input`): `35`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 41, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514a     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 53 (in hex `0x35`). The processor calculates 53 − 48 = 5 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x35` and is now `0x5`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 41, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x55555555514a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514e     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `5`, with the number `9`. Secretly it subtracts: 5 − 9 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 41, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <To_Number.To_Number_Next+12>:    ja     0x55555555515b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 41, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x555555555150 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555153     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 10 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 41, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x555555555153 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555156     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held `0`. `r10d` holds `5`. The processor calculates 0 + 5 = 5 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rip` was `0x555555555153` and is now `0x555555555156`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 41, line 52: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555156 <To_Number.To_Number_Next+20>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555159     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rdi` held `0x555555558010`. `inc` adds 1, and now it holds `0x555555558011`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558011`. `rip` was `0x555555555156` and is now `0x555555555159`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 41, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x555555555159 <To_Number.To_Number_Next+23>:    jmp    0x555555555142 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555159` and is now `0x555555555142`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 41, line 46: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555142 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x30
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x30               48                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/1xb 0x555555558011
0x555555558011:    0x30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558011`. That is the address: `0x555555558011`. That is the place that we call `Input+1`. It takes the small number 48 (in hex `0x30`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 48 (in hex `0x30`).
- **Registers:**  `r10` was `0x5` and is now `0x30`. `rip` was `0x555555555142` and is now `0x555555555146`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Input+1`): `30`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 41, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514a     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 48 (in hex `0x30`). The processor calculates 48 − 48 = 0 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x30` and is now `0x0`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 41, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x55555555514a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514e     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `9`. Secretly it subtracts: 0 − 9 = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 41, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <To_Number.To_Number_Next+12>:    ja     0x55555555515b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 41, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x555555555150 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555153     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 5 × 10 = 50. The result goes into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x32`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 41, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x555555555153 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555156     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 50 (in hex `0x32`). `r10d` holds `0`. The processor calculates 50 + 0 = 50 and puts the result into `eax`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x555555555156`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 41, line 52: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555156 <To_Number.To_Number_Next+20>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555159     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rdi` held `0x555555558011`. `inc` adds 1, and now it holds `0x555555558012`.
- **Registers:**  `rdi` was `0x555555558011` and is now `0x555555558012`. `rip` was `0x555555555156` and is now `0x555555555159`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 41, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x555555555159 <To_Number.To_Number_Next+23>:    jmp    0x555555555142 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555159` and is now `0x555555555142`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 41, line 46: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555142 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x37
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x37               55                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/1xb 0x555555558012
0x555555558012:    0x37
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Input+2`. It takes the small number 55 (in hex `0x37`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 55 (in hex `0x37`).
- **Registers:**  `r10` was `0x0` and is now `0x37`. `rip` was `0x555555555142` and is now `0x555555555146`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Input+2`): `37`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 41, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514a     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 55 (in hex `0x37`). The processor calculates 55 − 48 = 7 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x37` and is now `0x7`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 41, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x55555555514a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514e     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `7`, with the number `9`. Secretly it subtracts: 7 − 9 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 41, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <To_Number.To_Number_Next+12>:    ja     0x55555555515b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555150     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 1, `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`77 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 41, line 50: `imul eax, eax, 10`

*move all digits to the left*

```text
(gdb) x/i $rip
=> 0x555555555150 <To_Number.To_Number_Next+14>:    imul   eax,eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0x1f4              500                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555153     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 50 × 10 = 500. The result goes into `eax`.
- **Registers:**  `rax` was `0x32` and is now `0x1f4`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`6b c0 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 41, line 51: `add eax, r10d`

*add the new one*

```text
(gdb) x/i $rip
=> 0x555555555153 <To_Number.To_Number_Next+17>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558012     93824992247826         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555156     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 500 (in hex `0x1f4`). `r10d` holds `7`. The processor calculates 500 + 7 = 507 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1f4` and is now `0x1fb`. `rip` was `0x555555555153` and is now `0x555555555156`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 41, line 52: `inc rdi`

*go to the next letter*

```text
(gdb) x/i $rip
=> 0x555555555156 <To_Number.To_Number_Next+20>:    inc    rdi
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555159     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rdi` held `0x555555558012`. `inc` adds 1, and now it holds `0x555555558013`.
- **Registers:**  `rdi` was `0x555555558012` and is now `0x555555558013`. `rip` was `0x555555555156` and is now `0x555555555159`. The instruction is 3 bytes long (`48 ff c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 41, line 53: `jmp .To_Number_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x555555555159 <To_Number.To_Number_Next+23>:    jmp    0x555555555142 <To_Number.To_Number_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555142     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.To_Number_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555159` and is now `0x555555555142`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 41, line 46: `movzx r10d, byte [rdi]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x555555555142 <To_Number.To_Number_Next>:    movzx  r10d,BYTE PTR [rdi]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x20
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x20               32                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/1xb 0x555555558013
0x555555558013:    0x20
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558013`. That is the address: `0x555555558013`. That is the place that we call `Input+3`. It takes the small number 32 (in hex `0x20`) from the memory at `[rdi]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 32 (in hex `0x20`).
- **Registers:**  `r10` was `0x7` and is now `0x20`. `rip` was `0x555555555142` and is now `0x555555555146`. The instruction is 4 bytes long (`44 0f b6 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Input+3`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 41, line 47: `sub r10d, '0'`

*turn it into a digit*

```text
(gdb) x/i $rip
=> 0x555555555146 <To_Number.To_Number_Next+4>:    sub    r10d,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514a     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 32 (in hex `0x20`). The processor calculates 32 − 48 = -16 and puts the result into `r10d`.
- **Registers:**  `r10` was `0x20` and is now `0xfffffff0`. `rip` was `0x555555555146` and is now `0x55555555514a`. The instruction is 4 bytes long (`41 83 ea 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 41, line 48: `cmp r10d, 9`

*is it a digit?*

```text
(gdb) x/i $rip
=> 0x55555555514a <To_Number.To_Number_Next+8>:    cmp    r10d,0x9
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555514e     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `0xfffffff0` (with a sign that is -16), with the number `9`. Secretly it subtracts: -16 − 9 = -25. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`41 83 fa 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 41, line 49: `ja .To_Number_Done`

*no, stop*

```text
(gdb) x/i $rip
=> 0x55555555514e <To_Number.To_Number_Next+12>:    ja     0x55555555515b <To_Number.To_Number_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555515b     <To_Number.To_Numbe…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x000055555555516c    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was above, without a sign? That is so when CF is 0 and ZF is 0. Right now `CF` = 0, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.To_Number_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x55555555515b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 41, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515b <To_Number.To_Number_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555516c`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555515b` and is now `0x55555555516c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `6c 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 41, line 70: `inc eax`

*one more*

```text
(gdb) x/i $rip
=> 0x55555555516c <main+16>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1fc              508                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516e     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 507 (in hex `0x1fb`). `inc` adds 1, and now it holds 508 (in hex `0x1fc`).
- **Registers:**  `rax` was `0x1fb` and is now `0x1fc`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 41, line 72: `mov esi, eax`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Show>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x1fc              508                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1fc              508                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558013     93824992247827         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555170     <main.main_Show+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is 508 (in hex `0x1fc`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x1fc`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 41, line 73: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Show+2>:    lea    rdi,[rip+0x2ea2]        # 0x555555558019
(gdb) stepi
(gdb) info registers
  rax 0x1fc              508                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1fc              508                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555177     <main.main_Show+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558019` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558013` and is now `0x555555558019`. `rip` was `0x555555555170` and is now `0x555555555177`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 41, line 74: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show+9>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xfffffff0         4294967280             ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1fc              508                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558019     93824992247833         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Show+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 508 (in hex `0x1fc`).
- **Registers:**  `rax` was `0x1fc` and is now `0x0`. `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 41, line 75: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Show+11>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517e
(gdb) continue
(gdb) info registers
* rax 0x4                4                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x4                4                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x1fc` and is now `0x7fffffffe810`. `rdi` was `0x555555558019` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x4`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0xfffffff0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555179` and is now `0x55555555517e`. The instruction is 5 bytes long (`e8 b2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 41, line 77: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x4                4                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `4`.
- **Registers:**  `rax` was `0x4` and is now `0x0`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 41, line 78: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555184     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x4                4                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x000055555555515c    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 41 of 41, line 79: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x4                4                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x000055555555515c
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x4791a81c3b641682
(gdb) x/13xb 0x555555558010
0x555555558010:    0x35    0x30    0x37    0x20    0x6b    0x65    0x79    0x73
0x555555558018:    0x00    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555184` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `name.asm`: the source code

```nasm
;
; FILE: name.asm
;
; DESCRIPTION:
; Asks for a name and greets.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NEW_LINE                      equ 10                            ; code of the Enter key
NO_MORE                       equ -1                            ; what getchar gives at the end
SIZE                          equ 16                            ; room for 15 letters and a 0

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "What is your name? ", 0                            ; question
Text_Hello:
  db        "Hello, %s! Your name has %d letters.", 10, 0       ; answer

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Name:
  resb      SIZE                                                ; the name that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one line from the keyboard.
;
; @details It never writes more than fits, and it always ends with a 0.
;
; @param   rdi  address of the room
; @param   esi  size of the room in bytes
; @retval  eax  how many letters
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the address
  lea       r13d, [rsi-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar wrt ..plt                                   ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads a name and shows it.
;
; @details A name that is too long is cut off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Ask:
  lea       rdi, [Text_Ask]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Name]                                         ; load address of the room
  mov       esi, SIZE                                           ; load its size
  call      Read_Line                                           ; read the name
  mov       ebx, eax                                            ; keep the count
.main_Answer:
  lea       rdi, [Text_Hello]                                   ; load address of the line
  lea       rsi, [Name]                                         ; load address of the name
  mov       edx, ebx                                            ; load the count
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
| 14       | `extern getchar`                                          | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `NEW_LINE equ 10`                                         | It gives a number a name: `NEW_LINE` means `10` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `NO_MORE equ -1`                                          | It gives a number a name: `NO_MORE` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `SIZE equ 16`                                             | It gives a number a name: `SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `Text_Ask:`                                               | A name for the memory that follows. In the code, `Text_Ask` is the address of its first byte, and `[Text_Ask]` is what lies there. |
| 29       | `db "What is your name? ", 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text_Hello:`                                             | A name for the memory that follows. In the code, `Text_Hello` is the address of its first byte, and `[Text_Hello]` is what lies there. |
| 31       | `db "Hello, %s! Your name has %d letters.", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Name:`                                                   | A name for the memory that follows. In the code, `Name` is the address of its first byte, and `[Name]` is what lies there. |
| 39       | `resb SIZE`                                               | It reserves room in memory: `SIZE` times 1 byte. It is 0 when the program starts. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 56       | `Read_Line:`                                              | The function `Read_Line` begins here. What it does: Reads one line from the keyboard. |
| 57       | `.Read_Line_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Push_Registers`. |
| 58       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 60       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 62       | `lea r13d, [rsi-1]`                                       | It works out the address in `rsi` minus 1 and puts this address into `r13d`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov r12d, 0`                                             | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 64       | `.Read_Line_Next:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Next`. |
| 65       | `call getchar wrt ..plt`                                  | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `cmp eax, NEW_LINE`                                       | It compares the number in `eax` (4 bytes) with the number `NEW_LINE` (that is 10). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `je .Read_Line_Done`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Line_Done`. If no, it simply goes on with the next line. |
| 68       | `cmp eax, NO_MORE`                                        | It compares the number in `eax` (4 bytes) with the number `NO_MORE` (that is -1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 69       | `je .Read_Line_Done`                                      | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Read_Line_Done`. If no, it simply goes on with the next line. |
| 70       | `cmp r12d, r13d`                                          | It compares the number in `r12d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jge .Read_Line_Next`                                     | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Read_Line_Next`. If no, it simply goes on with the next line. |
| 72       | `mov [rbx+r12], al`                                       | It copies the number in `al` into the memory at the address in `rbx` plus `r12` (1 byte). The old number there is gone. No flag changes. |
| 73       | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 74       | `jmp .Read_Line_Next`                                     | It jumps to `.Read_Line_Next`, always, without a question. The program goes on there. No flag changes. |
| 75       | `.Read_Line_Done:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Done`. |
| 76       | `mov byte [rbx+r12], 0`                                   | It copies the number 0 into the memory at the address in `rbx` plus `r12` (1 byte). The old number there is gone. No flag changes. |
| 77       | `mov eax, r12d`                                           | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 78       | `.Read_Line_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Line_Pop_Registers`. |
| 79       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 92       | `main:`                                                   | The function `main` begins here. What it does: Reads a name and shows it. |
| 93       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 94       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 95       | `.main_Ask:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 96       | `lea rdi, [Text_Ask]`                                     | It works out the address of `Text_Ask` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 98       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 99       | `lea rdi, [Name]`                                         | It works out the address of `Name` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `mov esi, SIZE`                                           | It puts the number `SIZE` (that is 16) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 101      | `call Read_Line`                                          | It calls the function `Read_Line`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Line`. When `Read_Line` is done, its `ret` comes back to the next line. What `Read_Line` does: Reads one line from the keyboard. |
| 102      | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 103      | `.main_Answer:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Answer`. |
| 104      | `lea rdi, [Text_Hello]`                                   | It works out the address of `Text_Hello` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 105      | `lea rsi, [Name]`                                         | It works out the address of `Name` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 106      | `mov edx, ebx`                                            | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 107      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 108      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 109      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 110      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 111      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 112      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 118      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `name` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK041
$ nasm -f elf64 name.asm
$ gcc name.o -o name
$ gdb -q ./name
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < name.in
Breakpoint 1, 0x000055555555518d in main ()
(gdb) x/i $rip
=> 0x55555555518d <main>:    push   rbx
```

This program waits for the keyboard. For the book we typed this, one after the other: `Ada`. It stands in the file `name.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 41 name
```

#### Step 1 of 61, line 94: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555518d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffead8     140737488349912        r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffeac8     140737488349896        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518e     <main.main_Ask>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x55555555518d` and is now `0x55555555518e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 61, line 96: `lea rdi, [Text_Ask]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Ask>:    lea    rdi,[rip+0x2e7b]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffead8     140737488349912        r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffeac8     140737488349896        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555195     <main.main_Ask+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Ask`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555518e` and is now `0x555555555195`. The instruction is 7 bytes long (`48 8d 3d 7b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 61, line 97: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Ask+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffead8     140737488349912        r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffeac8     140737488349896        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555197     <main.main_Ask+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555195` and is now `0x555555555197`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 61, line 98: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Ask+9>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555519c     <main.main_Ask+14>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffead8` and is now `0x0`. `rsi` was `0x7fffffffeac8` and is now `0x2`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555197` and is now `0x55555555519c`. The instruction is 5 bytes long (`e8 94 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 61, line 99: `lea rdi, [Name]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Ask+14>:    lea    rdi,[rip+0x2ead]        # 0x555555558050
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a3     <main.main_Ask+21>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rdi`. This is the address of `Text_Hello+44`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x555555558050`. `rip` was `0x55555555519c` and is now `0x5555555551a3`. The instruction is 7 bytes long (`48 8d 3d ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 61, line 100: `mov esi, SIZE`

*load its size*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <main.main_Ask+21>:    mov    esi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551a8     <main.main_Ask+26>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `esi`. That fills 4 bytes. Before, `esi` held `2`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x10`. `rip` was `0x5555555551a3` and is now `0x5555555551a8`. The instruction is 5 bytes long (`be 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 101: `call Read_Line`

*read the name*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Ask+26>:    call   0x555555555150 <Read_Line.Read_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555150     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551ad    0x0000000000000000
0x7fffffffe998:    0x00007ffff7c2a601    0x00007fffffffea80
0x7fffffffe9a8:    0x00007fffffffeac8    0x00000001f7fc0000
0x7fffffffe9b8:    0x000055555555518d    0x00007fffffffea00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ad`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Read_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x5555555551a8` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `ad 51 55 55 55 55 00 00`. As a number that is `0x5555555551ad`.

#### Step 8 of 61, line 58: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <Read_Line.Read_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555151     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe988` becomes `0x7fffffffe980`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe980`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe980`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 9 of 61, line 59: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555151 <Read_Line.Read_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe978     0x7fffffffe978       * rip    0x555555555153     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe978:    0x00007fffffffeac8    0x0000000000000000
0x7fffffffe988:    0x00005555555551ad    0x0000000000000000
0x7fffffffe998:    0x00007ffff7c2a601    0x00007fffffffea80
0x7fffffffe9a8:    0x00007fffffffeac8    0x00000001f7fc0000
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe980` becomes `0x7fffffffe978`. Then the number `0x7fffffffeac8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe980` and is now `0x7fffffffe978`. `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe978`, holds `c8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeac8`.

#### Step 10 of 61, line 60: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Read_Line.Read_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555155     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe978` becomes `0x7fffffffe970`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe978` and is now `0x7fffffffe970`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe970`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 11 of 61, line 61: `mov rbx, rdi`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555155 <Read_Line.Read_Line_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558050     93824992247888         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555158     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558050`. Before, `rbx` held `0`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558050`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 61, line 62: `lea r13d, [rsi-1]`

*keep the size, without the 0*

```text
(gdb) x/i $rip
=> 0x555555555158 <Read_Line.Read_Line_Push_Registers+8>:    lea    r13d,[rsi-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x10               16                   * r13 0xf                15                     fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555515c     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsi` holds 16 (in hex `0x10`). The result 15 (in hex `0xf`) goes into `r13d`.
- **Registers:**  `r13` was `0x1` and is now `0xf`. `rip` was `0x555555555158` and is now `0x55555555515c`. The instruction is 4 bytes long (`44 8d 6e ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 61, line 63: `mov r12d, 0`

*no letter is read yet*

```text
(gdb) x/i $rip
=> 0x55555555515c <Read_Line.Read_Line_Push_Registers+12>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x10               16                     r13 0xf                15                     fs     0x0                0
  rdi 0x555555558050     93824992247888         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555162     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffeac8` (with a sign that is -5432). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeac8` and is now `0x0`. `rip` was `0x55555555515c` and is now `0x555555555162`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 61, line 65: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <Read_Line.Read_Line_Next>:    call   0x555555555040 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888       * r10 0x0                0                      ss     0x2b               43
* rcx 0x7ffff7ca0506     140737350599942      * r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
* rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555167     <Read_Line.Read_Lin…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x217              [ CF PF AF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 65 (in hex `0x41`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x41`. `rcx` was `0x0` and is now `0x7ffff7ca0506`. `rdx` was `0x0` and is now `0x55555555a021`. `rsi` was `0x10` and is now `0x55555555a020`. `rdi` was `0x555555558050` and is now `0x0`. `r8` was `0x20` and is now `0x0`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x202`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 d9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 61, line 66: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x555555555167 <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 65 (in hex `0x41`), with the number 10 (in hex `0xa`). Secretly it subtracts: 65 − 10 = 55. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 67: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x55555555516a <Read_Line.Read_Line_Next+8>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516c     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 68: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x55555555516c <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516f     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 65 (in hex `0x41`), with the number `0xffffffff`. Secretly it subtracts: 65 − -1 = 66. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 69: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555516f <Read_Line.Read_Line_Next+13>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555171     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 70: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555171 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555174     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `0`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 0 − 15 = -15. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 71: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x555555555174 <Read_Line.Read_Line_Next+18>:    jge    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555176     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 61, line 72: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x555555555176 <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x0                0                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/1xb 0x555555558050
0x555555558050:    0x41
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050` and `r12` holds `0`. It calculates `rbx+r12` and gets `0x555555558050`. That is the place that we call `Text_Hello+44`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 65 (in hex `0x41`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555176` and is now `0x55555555517a`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Text_Hello+44`) were `00` and are now `41`. The lowest byte stands first.

#### Step 22 of 61, line 73: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x55555555517a <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033       * r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517d     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 61, line 74: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x55555555517d <Read_Line.Read_Line_Next+27>:    jmp    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555162     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 61, line 65: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <Read_Line.Read_Line_Next>:    call   0x555555555040 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555167     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 100 (in hex `0x64`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x41` and is now `0x64`. `rdx` was `0x55555555a021` and is now `0x55555555a022`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 d9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 61, line 66: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x555555555167 <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the number 10 (in hex `0xa`). Secretly it subtracts: 100 − 10 = 90. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 67: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x55555555516a <Read_Line.Read_Line_Next+8>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516c     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 68: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x55555555516c <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516f     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the number `0xffffffff`. Secretly it subtracts: 100 − -1 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 61, line 69: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555516f <Read_Line.Read_Line_Next+13>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555171     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 61, line 70: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555171 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555174     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 1 − 15 = -14. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 71: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x555555555174 <Read_Line.Read_Line_Next+18>:    jge    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555176     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 72: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x555555555176 <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x1                1                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/1xb 0x555555558051
0x555555558051:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050` and `r12` holds `1`. It calculates `rbx+r12` and gets `0x555555558051`. That is the place that we call `Text_Hello+45`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 100 (in hex `0x64`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555176` and is now `0x55555555517a`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558051` (`Text_Hello+45`) were `00` and are now `64`. The lowest byte stands first.

#### Step 32 of 61, line 73: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x55555555517a <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034       * r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517d     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 74: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x55555555517d <Read_Line.Read_Line_Next+27>:    jmp    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a022     93824992256034         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555162     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 65: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <Read_Line.Read_Line_Next>:    call   0x555555555040 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555167     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 97 (in hex `0x61`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x61`. `rdx` was `0x55555555a022` and is now `0x55555555a023`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 d9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 61, line 66: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x555555555167 <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 97 (in hex `0x61`), with the number 10 (in hex `0xa`). Secretly it subtracts: 97 − 10 = 87. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 61, line 67: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x55555555516a <Read_Line.Read_Line_Next+8>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516c     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`74 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 61, line 68: `cmp eax, NO_MORE`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x55555555516c <Read_Line.Read_Line_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516f     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 97 (in hex `0x61`), with the number `0xffffffff`. Secretly it subtracts: 97 − -1 = 98. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 69: `je .Read_Line_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x55555555516f <Read_Line.Read_Line_Next+13>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555171     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 61, line 70: `cmp r12d, r13d`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555171 <Read_Line.Read_Line_Next+15>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555174     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with `r13d`, which holds 15 (in hex `0xf`). Secretly it subtracts: 2 − 15 = -13. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 61, line 71: `jge .Read_Line_Next`

*yes, forget the letter*

```text
(gdb) x/i $rip
=> 0x555555555174 <Read_Line.Read_Line_Next+18>:    jge    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555176     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`7d ec`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 72: `mov [rbx+r12], al`

*store the letter*

```text
(gdb) x/i $rip
=> 0x555555555176 <Read_Line.Read_Line_Next+20>:    mov    BYTE PTR [rbx+r12*1],al
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x2                2                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/1xb 0x555555558052
0x555555558052:    0x61
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050` and `r12` holds `2`. It calculates `rbx+r12` and gets `0x555555558052`. That is the place that we call `Text_Hello+46`. It copies 1 byte from `al` into the memory at `[rbx+r12]`. The number is 97 (in hex `0x61`). Before, the memory at `[rbx+r12]` held `0`. That old number is gone now. `al` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555176` and is now `0x55555555517a`. The instruction is 4 bytes long (`42 88 04 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558052` (`Text_Hello+46`) were `00` and are now `61`. The lowest byte stands first.

#### Step 42 of 61, line 73: `inc r12d`

*count it*

```text
(gdb) x/i $rip
=> 0x55555555517a <Read_Line.Read_Line_Next+24>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035       * r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517d     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 74: `jmp .Read_Line_Next`

*go on*

```text
(gdb) x/i $rip
=> 0x55555555517d <Read_Line.Read_Line_Next+27>:    jmp    0x555555555162 <Read_Line.Read_Line_Next>
(gdb) stepi
(gdb) info registers
  rax 0x61               97                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a023     93824992256035         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555162     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Read_Line_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555517d` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 61, line 65: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x555555555162 <Read_Line.Read_Line_Next>:    call   0x555555555040 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555167     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x61` and is now `0xa`. `rdx` was `0x55555555a023` and is now `0x55555555a024`. `rip` was `0x555555555162` and is now `0x555555555167`. The instruction is 5 bytes long (`e8 d9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 61, line 66: `cmp eax, NEW_LINE`

*was it the Enter key?*

```text
(gdb) x/i $rip
=> 0x555555555167 <Read_Line.Read_Line_Next+5>:    cmp    eax,0xa
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516a     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 10 (in hex `0xa`), with the number 10 (in hex `0xa`). Secretly it subtracts: 10 − 10 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555167` and is now `0x55555555516a`. The instruction is 3 bytes long (`83 f8 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 61, line 67: `je .Read_Line_Done`

*yes, the line is complete*

```text
(gdb) x/i $rip
=> 0x55555555516a <Read_Line.Read_Line_Next+8>:    je     0x55555555517f <Read_Line.Read_Line_Done>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517f     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Read_Line_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555516a` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 61, line 76: `mov byte [rbx+r12], 0`

*end the text*

```text
(gdb) x/i $rip
=> 0x55555555517f <Read_Line.Read_Line_Done>:    mov    BYTE PTR [rbx+r12*1],0x0
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555184     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050` and `r12` holds `3`. It calculates `rbx+r12` and gets `0x555555558053`. That is the place that we call `Text_Hello+47`. It puts the number `0` into the memory at `[rbx+r12]`. That fills 1 byte. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`42 c6 04 23 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558053` (`Text_Hello+47`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 48 of 61, line 77: `mov eax, r12d`

*load the count*

```text
(gdb) x/i $rip
=> 0x555555555184 <Read_Line.Read_Line_Done+5>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0xf                15                     fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555187     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000001    0x00007fffffffeac8
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `3`. Before, `eax` held 10 (in hex `0xa`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x3`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 61, line 79: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555187 <Read_Line.Read_Line_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x3                3                      es     0x0                0
  rsi 0x55555555a020     93824992256032       * r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe978     0x7fffffffe978       * rip    0x555555555189     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe978:    0x00007fffffffeac8    0x0000000000000000
0x7fffffffe988:    0x00005555555551ad    0x0000000000000000
0x7fffffffe998:    0x00007ffff7c2a601    0x00007fffffffea80
0x7fffffffe9a8:    0x00007fffffffeac8    0x00000001f7fc0000
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe970` becomes `0x7fffffffe978`.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe978`. `r13` was `0xf` and is now `0x1`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe970`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 61, line 80: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555189 <Read_Line.Read_Line_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036       * r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x55555555518b     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000000    0x00005555555551ad
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeac8`. Then `rsp` becomes 8 larger: `0x7fffffffe978` becomes `0x7fffffffe980`.
- **Registers:**  `rsp` was `0x7fffffffe978` and is now `0x7fffffffe980`. `r12` was `0x3` and is now `0x7fffffffeac8`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe978`. There stood `c8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 61, line 81: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555518b <Read_Line.Read_Line_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x55555555518c     <Read_Line.Read_Lin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x00005555555551ad    0x0000000000000000
0x7fffffffe998:    0x00007ffff7c2a601    0x00007fffffffea80
0x7fffffffe9a8:    0x00007fffffffeac8    0x00000001f7fc0000
0x7fffffffe9b8:    0x000055555555518d    0x00007fffffffea00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe980` becomes `0x7fffffffe988`.
- **Registers:**  `rbx` was `0x555555558050` and is now `0x0`. `rsp` was `0x7fffffffe980` and is now `0x7fffffffe988`. `rip` was `0x55555555518b` and is now `0x55555555518c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe980`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 61, line 82: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555518c <Read_Line.Read_Line_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551ad     <main.main_Ask+31>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ad`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x55555555518c` and is now `0x5555555551ad`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `ad 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 61, line 102: `mov ebx, eax`

*keep the count*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main.main_Ask+31>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551af     <main.main_Answer>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `3`. Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x3`. `rip` was `0x5555555551ad` and is now `0x5555555551af`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 61, line 104: `lea rdi, [Text_Hello]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551af <main.main_Answer>:    lea    rdi,[rip+0x2e6e]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551b6     <main.main_Answer+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text_Hello`.
- **Registers:**  `rdi` was `0x0` and is now `0x555555558024`. `rip` was `0x5555555551af` and is now `0x5555555551b6`. The instruction is 7 bytes long (`48 8d 3d 6e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 105: `lea rsi, [Name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main.main_Answer+7>:    lea    rsi,[rip+0x2e93]        # 0x555555558050
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a024     93824992256036         r12 0x7fffffffeac8     140737488349896        es     0x0                0
* rsi 0x555555558050     93824992247888         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551bd     <main.main_Answer+1…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rsi`. This is the address of `Text_Hello+44`.
- **Registers:**  `rsi` was `0x55555555a020` and is now `0x555555558050`. `rip` was `0x5555555551b6` and is now `0x5555555551bd`. The instruction is 7 bytes long (`48 8d 35 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 61, line 106: `mov edx, ebx`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main.main_Answer+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x555555558050     93824992247888         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551bf     <main.main_Answer+1…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held `0x5555a024`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x55555555a024` and is now `0x3`. `rip` was `0x5555555551bd` and is now `0x5555555551bf`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 61, line 107: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Answer+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x555555558050     93824992247888         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c1     <main.main_Answer+1…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x5555555551bf` and is now `0x5555555551c1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 61, line 108: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c1 <main.main_Answer+18>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551c6
(gdb) continue
(gdb) info registers
* rax 0x25               37                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c6     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 37 (in hex `0x25`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x25`. `rcx` was `0x7ffff7ca0506` and is now `0x0`. `rdx` was `0x3` and is now `0x0`. `rsi` was `0x555555558050` and is now `0x7fffffffe7e1`. `rdi` was `0x555555558024` and is now `0x7fffffffe7b0`. `r10` was `0x0` and is now `0x1`. `r11` was `0x202` and is now `0x0`. `rip` was `0x5555555551c1` and is now `0x5555555551c6`. The instruction is 5 bytes long (`e8 6a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 61, line 110: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551c6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x5555555551c8     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 37 (in hex `0x25`).
- **Registers:**  `rax` was `0x25` and is now `0x0`. `rip` was `0x5555555551c6` and is now `0x5555555551c8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 61, line 111: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551c8 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x5555555551c9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007ffff7c2a601    0x00007fffffffea80
0x7fffffffe9a8:    0x00007fffffffeac8    0x00000001f7fc0000
0x7fffffffe9b8:    0x000055555555518d    0x00007fffffffea00
0x7fffffffe9c8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x5555555551c8` and is now `0x5555555551c9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 61, line 112: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeac8     140737488349896        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea40     0x7fffffffea40         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x00007fffffffea80    0x00007fffffffeac8
0x7fffffffe9b0:    0x00000001f7fc0000    0x000055555555518d
0x7fffffffe9c0:    0x00007fffffffea00    0x00007ffff7fe2d46
0x7fffffffe9d0:    0x0000000000000000    0xe9f34cc08407c413
(gdb) x/58xb 0x555555558010
0x555555558010:    0x57    0x68    0x61    0x74    0x20    0x69    0x73    0x20
0x555555558018:    0x79    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d
0x555555558020:    0x65    0x3f    0x20    0x00    0x48    0x65    0x6c    0x6c
0x555555558028:    0x6f    0x2c    0x20    0x25    0x73    0x21    0x20    0x59
0x555555558030:    0x6f    0x75    0x72    0x20    0x6e    0x61    0x6d    0x65
0x555555558038:    0x20    0x68    0x61    0x73    0x20    0x25    0x64    0x20
0x555555558040:    0x6c    0x65    0x74    0x74    0x65    0x72    0x73    0x2e
0x555555558048:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x5555555551c9` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [29-input.pdf](../textbook/steps/29-input.pdf) shows the steps of the other programs of this chapter, too: `adding` (47), `broken` (5), `order` (8), `walk` (777), `yesno` (56).

[Back to Week 41](WEEK041.md)
