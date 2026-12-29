# Week 30a: Every Line and Every Step in GDB

This is the second notebook of [Week 30](WEEK030.md), *Comparing and Jumping: cmp and the Conditional Jumps*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `twoways.asm`: the source code

```nasm
;
; FILE: twoways.asm
;
; DESCRIPTION:
; Compares the same bits in two ways.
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
Text_Signed:
  db        "with a sign:     %d", 10, 0                        ; line for the first answer
Text_Unsigned:
  db        "without a sign:  %d", 10, 0                        ; line for the second answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks if -1 is less than 1, with jl and with jb.
;
; @details The answer is 1 for yes and 0 for no.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, -1                                             ; load the first number
.main_Signed:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jl        .main_Show_Signed                                   ; branch if less, with a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Signed:
  lea       rdi, [Text_Signed]                                  ; load address of the line
  mov       esi, r12d                                           ; load the answer
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Unsigned:
  mov       r12d, 1                                             ; expect yes
  cmp       ebx, 1                                              ; compare both numbers
  jb        .main_Show_Unsigned                                 ; branch if below, without a sign
  mov       r12d, 0                                             ; the answer is no
.main_Show_Unsigned:
  lea       rdi, [Text_Unsigned]                                ; load address of the line
  mov       esi, r12d                                           ; load the answer
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Signed:`                                            | A name for the memory that follows. In the code, `Text_Signed` is the address of its first byte, and `[Text_Signed]` is what lies there. |
| 24       | `db "with a sign: %d", 10, 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Unsigned:`                                          | A name for the memory that follows. In the code, `Text_Unsigned` is the address of its first byte, and `[Text_Unsigned]` is what lies there. |
| 26       | `db "without a sign: %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                                   | The function `main` begins here. What it does: Asks if -1 is less than 1, with jl and with jb. |
| 43       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `mov ebx, -1`                                             | It puts the number -1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 48       | `.main_Signed:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Signed`. |
| 49       | `mov r12d, 1`                                             | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 50       | `cmp ebx, 1`                                              | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jl .main_Show_Signed`                                    | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Show_Signed`. If no, it simply goes on with the next line. |
| 52       | `mov r12d, 0`                                             | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 53       | `.main_Show_Signed:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show_Signed`. |
| 54       | `lea rdi, [Text_Signed]`                                  | It works out the address of `Text_Signed` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 56       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 57       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 58       | `.main_Unsigned:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Unsigned`. |
| 59       | `mov r12d, 1`                                             | It puts the number 1 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 60       | `cmp ebx, 1`                                              | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 61       | `jb .main_Show_Unsigned`                                  | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Show_Unsigned`. If no, it simply goes on with the next line. |
| 62       | `mov r12d, 0`                                             | It puts the number 0 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 63       | `.main_Show_Unsigned:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show_Unsigned`. |
| 64       | `lea rdi, [Text_Unsigned]`                                | It works out the address of `Text_Unsigned` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `twoways` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK030
$ nasm -f elf64 twoways.asm
$ gcc twoways.o -o twoways
$ gdb -q ./twoways
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 30 twoways
```

#### Step 1 of 26, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f0     0x7fffffffe8f0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8f8` becomes `0x7fffffffe8f0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8f8` and is now `0x7fffffffe8f0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8f0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 26, line 45: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e8     0x7fffffffe8e8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e8:    0x00007fffffffea28    0x0000000000000000
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x0000555555555140    0x00007fffffffe960
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8f0` becomes `0x7fffffffe8e8`. Then the number `0x7fffffffea28` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8f0` and is now `0x7fffffffe8e8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8e8`, holds `28 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea28`.

#### Step 3 of 26, line 46: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8e8`. The processor calculates 0x7fffffffe8e8 − 8 = 0x7fffffffe8e0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8e8` and is now `0x7fffffffe8e0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 26, line 47: `mov ebx, -1`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    mov    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555514c     <main.main_Signed>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0xffffffff`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`bb ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 26, line 49: `mov r12d, 1`

*expect yes*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Signed>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752      * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555152     <main.main_Signed+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffea28` (with a sign that is -5592). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffea28` and is now `0x1`. `rip` was `0x55555555514c` and is now `0x555555555152`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 26, line 50: `cmp ebx, 1`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Signed+6>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555155     <main.main_Signed+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 26, line 51: `jl .main_Show_Signed`

*branch if less, with a sign*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Signed+9>:    jl     0x55555555515d <main.main_Show_Signed>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555515d     <main.main_Show_Sig…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show_Signed`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555155` and is now `0x55555555515d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 26, line 54: `lea rdi, [Text_Signed]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515d <main.main_Show_Signed>:    lea    rdi,[rip+0x2eac]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555164     <main.main_Show_Sig…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Signed`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 26, line 55: `mov esi, r12d`

*load the answer*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Show_Signed+7>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555167     <main.main_Show_Sig…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `1`. Before, `esi` held `0xffffea28` (with a sign that is -5592). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffea28` and is now `0x1`. `rip` was `0x555555555164` and is now `0x555555555167`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 26, line 56: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Show_Signed+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Show_Sig…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 26, line 57: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show_Signed+12>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555516e
(gdb) continue
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295           * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Unsigned>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffea38` and is now `0x0`. `rsi` was `0x1` and is now `0x2`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 26, line 59: `mov r12d, 1`

*expect yes*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Unsigned>:    mov    r12d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555174     <main.main_Unsigned…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It puts the number `1` into `r12d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555516e` and is now `0x555555555174`. The instruction is 6 bytes long (`41 bc 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 26, line 60: `cmp ebx, 1`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Unsigned+6>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555177     <main.main_Unsigned…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `0xffffffff` (with a sign that is -1), with the number `1`. Secretly it subtracts: -1 − 1 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 26, line 61: `jb .main_Show_Unsigned`

*branch if below, without a sign*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Unsigned+9>:    jb     0x55555555517f <main.main_Show_Unsigned>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Unsigned…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`72 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 26, line 62: `mov r12d, 0`

*the answer is no*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Unsigned+11>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555517f     <main.main_Show_Uns…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555555179` and is now `0x55555555517f`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 26, line 64: `lea rdi, [Text_Unsigned]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Show_Unsigned>:    lea    rdi,[rip+0x2e9f]        # 0x555555558025
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555186     <main.main_Show_Uns…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558025` goes into `rdi`. This is the address of `Text_Unsigned`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558025`. `rip` was `0x55555555517f` and is now `0x555555555186`. The instruction is 7 bytes long (`48 8d 3d 9f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 26, line 65: `mov esi, r12d`

*load the answer*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Show_Unsigned+7>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555189     <main.main_Show_Uns…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. Before, `esi` held `2`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x0`. `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 26, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Show_Unsigned+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555518b     <main.main_Show_Uns…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 26, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Show_Unsigned+12>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555190
(gdb) continue
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295           * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555190     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558025` and is now `0x7fffffffe700`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`e8 a0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 26, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555192     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x555555555190` and is now `0x555555555192`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 26, line 70: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e8     0x7fffffffe8e8       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e8:    0x00007fffffffea28    0x0000000000000000
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x0000555555555140    0x00007fffffffe960
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8e0`. The processor calculates 0x7fffffffe8e0 + 8 = 0x7fffffffe8e8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8e0` and is now `0x7fffffffe8e8`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 26, line 71: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f0     0x7fffffffe8f0       * rip    0x555555555198     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffea28`. Then `rsp` becomes 8 larger: `0x7fffffffe8e8` becomes `0x7fffffffe8f0`.
- **Registers:**  `rsp` was `0x7fffffffe8e8` and is now `0x7fffffffe8f0`. `r12` was `0x0` and is now `0x7fffffffea28`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8e8`. There stood `28 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 26, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f8     0x7fffffffe8f8       * rip    0x555555555199     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x0000555555555140    0x00007fffffffe960
0x7fffffffe928:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe8f0` becomes `0x7fffffffe8f8`.
- **Registers:**  `rbx` was `0xffffffff` and is now `0x0`. `rsp` was `0x7fffffffe8f0` and is now `0x7fffffffe8f8`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8f0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 26, line 73: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe900     0x7fffffffe900       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
0x7fffffffe930:    0x0000000000000000    0xd45ee2287075b9e4
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8f8` and is now `0x7fffffffe900`. `rip` was `0x555555555199` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8f8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `SF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+21
(gdb) continue
(gdb) set $eflags ^= 0x80
```

#### Step 25 of 26, line 51: `jl .main_Show_Signed`

*branch if less, with a sign*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Signed+9>:    jl     0x55555555515d <main.main_Show_Signed>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555157     <main.main_Signed+1…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`7c 06`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 26, line 52: `mov r12d, 0`

*the answer is no*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Signed+11>:    mov    r12d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752      * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555515d     <main.main_Show_Sig…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/42xb 0x555555558010
0x555555558010:    0x77    0x69    0x74    0x68    0x20    0x61    0x20    0x73
0x555555558018:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x20    0x20
0x555555558020:    0x20    0x25    0x64    0x0a    0x00    0x77    0x69    0x74
0x555555558028:    0x68    0x6f    0x75    0x74    0x20    0x61    0x20    0x73
0x555555558030:    0x69    0x67    0x6e    0x3a    0x20    0x20    0x25    0x64
0x555555558038:    0x0a    0x00
```

- **What:** It puts the number `0` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555555157` and is now `0x55555555515d`. The instruction is 6 bytes long (`41 bc 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `health.asm`: the source code

```nasm
;
; FILE: health.asm
;
; DESCRIPTION:
; Chooses one of three messages.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEALTH                        equ 25                            ; health of the player
LOW                           equ 30                            ; below this it gets dangerous

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Defeated:
  db        "You are defeated.", 10, 0                          ; line for no health
Text_Careful:
  db        "Be careful!", 10, 0                                ; line for little health
Text_Fine:
  db        "You are fine.", 10, 0                              ; line for much health

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares the health and shows one line.
;
; @details Only one of the three parts runs. All of them meet again at .main_Show.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       eax, HEALTH                                         ; load the health
.main_Ask:
  cmp       eax, 0                                              ; compare with 0
  jle       .main_Defeated                                      ; branch if nothing is left
  cmp       eax, LOW                                            ; compare with the limit
  jl        .main_Careful                                       ; branch if it is less
.main_Fine:
  lea       rdi, [Text_Fine]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other parts
.main_Careful:
  lea       rdi, [Text_Careful]                                 ; load address of the warning
  jmp       .main_Show                                          ; skip the last part
.main_Defeated:
  lea       rdi, [Text_Defeated]                                ; load address of the bad line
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `HEALTH equ 25`                                           | It gives a number a name: `HEALTH` means `25` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `LOW equ 30`                                              | It gives a number a name: `LOW` means `30` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Defeated:`                                          | A name for the memory that follows. In the code, `Text_Defeated` is the address of its first byte, and `[Text_Defeated]` is what lies there. |
| 27       | `db "You are defeated.", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `Text_Careful:`                                           | A name for the memory that follows. In the code, `Text_Careful` is the address of its first byte, and `[Text_Careful]` is what lies there. |
| 29       | `db "Be careful!", 10, 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Text_Fine:`                                              | A name for the memory that follows. In the code, `Text_Fine` is the address of its first byte, and `[Text_Fine]` is what lies there. |
| 31       | `db "You are fine.", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                                   | The function `main` begins here. What it does: Compares the health and shows one line. |
| 48       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov eax, HEALTH`                                         | It puts the number `HEALTH` (that is 25) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `.main_Ask:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Ask`. |
| 52       | `cmp eax, 0`                                              | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 53       | `jle .main_Defeated`                                      | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Defeated`. If no, it simply goes on with the next line. |
| 54       | `cmp eax, LOW`                                            | It compares the number in `eax` (4 bytes) with the number `LOW` (that is 30). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 55       | `jl .main_Careful`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Careful`. If no, it simply goes on with the next line. |
| 56       | `.main_Fine:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fine`. |
| 57       | `lea rdi, [Text_Fine]`                                    | It works out the address of `Text_Fine` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 59       | `.main_Careful:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Careful`. |
| 60       | `lea rdi, [Text_Careful]`                                 | It works out the address of `Text_Careful` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 62       | `.main_Defeated:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Defeated`. |
| 63       | `lea rdi, [Text_Defeated]`                                | It works out the address of `Text_Defeated` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 65       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 70       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `health` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK030
$ nasm -f elf64 health.asm
$ gcc health.o -o health
$ gdb -q ./health
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 30 health
```

#### Step 1 of 18, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555144     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe918`. The processor calculates 0x7fffffffe918 − 8 = 0x7fffffffe910 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe918` and is now `0x7fffffffe910`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 18, line 50: `mov eax, HEALTH`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    mov    eax,0x19
(gdb) stepi
(gdb) info registers
* rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555149     <main.main_Ask>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It puts the number 25 (in hex `0x19`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x19`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`b8 19 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 18, line 52: `cmp eax, 0`

*compare with 0*

```text
(gdb) x/i $rip
=> 0x555555555149 <main.main_Ask>:    cmp    eax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555514c     <main.main_Ask+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 25 (in hex `0x19`), with the number `0`. Secretly it subtracts: 25 − 0 = 25. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`83 f8 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 18, line 53: `jle .main_Defeated`

*branch if nothing is left*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Ask+3>:    jle    0x555555555165 <main.main_Defeated>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555514e     <main.main_Ask+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x55555555514e`. The instruction is 2 bytes long (`7e 17`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 18, line 54: `cmp eax, LOW`

*compare with the limit*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Ask+5>:    cmp    eax,0x1e
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555151     <main.main_Ask+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `cmp` compares `eax`, which holds 25 (in hex `0x19`), with the number 30 (in hex `0x1e`). Secretly it subtracts: 25 − 30 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555151`. The instruction is 3 bytes long (`83 f8 1e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 18, line 55: `jl .main_Careful`

*branch if it is less*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Ask+8>:    jl     0x55555555515c <main.main_Careful>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555515c     <main.main_Careful>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Careful`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555151` and is now `0x55555555515c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 18, line 60: `lea rdi, [Text_Careful]`

*load address of the warning*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Careful>:    lea    rdi,[rip+0x2ec0]        # 0x555555558023
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x555555555163     <main.main_Careful+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558023` goes into `rdi`. This is the address of `Text_Careful`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558023`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`48 8d 3d c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 18, line 61: `jmp .main_Show`

*skip the last part*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Careful+7>:    jmp    0x55555555516c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516c     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555555163` and is now `0x55555555516c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 18, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea58     140737488349784        r12 0x7fffffffea48     140737488349768        es     0x0                0
  rsi 0x7fffffffea48     140737488349768        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558023     93824992247843         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9c0     0x7fffffffe9c0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe910     0x7fffffffe910       * rip    0x55555555516e     <main.main_Show+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe910:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe920:    0x00007fffffffea00    0x00007fffffffea48
0x7fffffffe930:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe940:    0x00007fffffffe980    0x00007ffff7fe2d46
(gdb) x/47xb 0x555555558010
0x555555558010:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558018:    0x64    0x65    0x66    0x65    0x61    0x74    0x65    0x64
0x555555558020:    0x2e    0x0a    0x00    0x42    0x65    0x20    0x63    0x61
0x555555558028:    0x72    0x65    0x66    0x75    0x6c    0x21    0x0a    0x00
0x555555558030:    0x59    0x6f    0x75    0x20    0x61    0x72    0x65    0x20
0x555555558038:    0x66    0x69    0x6e    0x65    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 25 (in hex `0x19`).
- **Registers:**  `rax` was `0x19` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 9 of the 18 steps of `health`.** You find all of them in the extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf).

The other steps follow in [Week 31a](../WEEK031/WEEK031a.md).

---

## More Programs

The extra book [22-jumps.pdf](../textbook/steps/22-jumps.pdf) shows the steps of the other programs of this chapter, too: `between` (8), `broken` (6), `fall` (6), `fixed` (7), `gaps` (7), `largest` (11), `leap` (18), `order` (6), `path` (10), `screen` (10).

[Back to Week 30](WEEK030.md)
