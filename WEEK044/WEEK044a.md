# Week 44a: Every Line and Every Step in GDB

This is the second notebook of [Week 44](WEEK044.md), *Finding Mistakes Like a Professional: Seven Steps and Three Cases*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `treasure.asm`: the source code

```nasm
;
; FILE: treasure.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        10, 20, 30, 40, 50                                  ; five heaps of coins
Trap:
  dd        1000                                                ; something else, behind the coins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should count 150 coins.
;
; @details It counts 1150.
;
; @param   None
; @retval  eax  should be 150
;
main:
.main_Start:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Coins]                                        ; load address of the first heap
  xor       eax, eax                                            ; nothing is counted yet
  xor       ecx, ecx                                            ; begin with the first heap
.main_Next:
  add       eax, [rbx+rcx*4]                                    ; add one heap
  inc       ecx                                                 ; go to the next heap
  cmp       ecx, 5                                              ; compare with the number of heaps
  jle       .main_Next                                          ; repeat for all heaps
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
| 14       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 21       | `Coins:`                                                  | A name for the memory that follows. In the code, `Coins` is the address of its first byte, and `[Coins]` is what lies there. |
| 22       | `dd 10, 20, 30, 40, 50`                                   | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 23       | `Trap:`                                                   | A name for the memory that follows. In the code, `Trap` is the address of its first byte, and `[Trap]` is what lies there. |
| 24       | `dd 1000`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                                   | The function `main` begins here. What it does: Should count 150 coins. |
| 41       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 42       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `lea rbx, [Coins]`                                        | It works out the address of `Coins` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 44       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 45       | `xor ecx, ecx`                                            | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 46       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 47       | `add eax, [rbx+rcx*4]`                                    | It adds the number in memory at the address in `rbx` plus `rcx` times 4 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 48       | `inc ecx`                                                 | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 49       | `cmp ecx, 5`                                              | It compares the number in `ecx` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 50       | `jle .main_Next`                                          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 51       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 52       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 58       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `treasure` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK044
$ nasm -f elf64 treasure.asm
$ gcc treasure.o -o treasure
$ gdb -q ./treasure
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 44 treasure
```

#### Step 1 of 30, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555131     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555130` and is now `0x555555555131`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 30, line 43: `lea rbx, [Coins]`

*load address of the first heap*

```text
(gdb) x/i $rip
=> 0x555555555131 <main+1>:    lea    rbx,[rip+0x2ed8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555138     <main+8>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Coins`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555131` and is now `0x555555555138`. The instruction is 7 bytes long (`48 8d 1d d8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 30, line 44: `xor eax, eax`

*nothing is counted yet*

```text
(gdb) x/i $rip
=> 0x555555555138 <main+8>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555138` and is now `0x55555555513a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 30, line 45: `xor ecx, ecx`

*begin with the first heap*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0x55557df8`.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x0`. `rip` was `0x55555555513a` and is now `0x55555555513c`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `0`. It calculates `rbx+rcx*4` and gets `0x555555558010`. That is the place that we call `Coins`. `eax` held `0`. The memory at `[rbx+rcx*4]` holds 10 (in hex `0xa`). The processor calculates 0 + 10 = 10 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0xa`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Coins`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 6 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555513c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `1`. It calculates `rbx+rcx*4` and gets `0x555555558014`. That is the place that we call `Coins+4`. `eax` held 10 (in hex `0xa`). The memory at `[rbx+rcx*4]` holds 20 (in hex `0x14`). The processor calculates 10 + 20 = 30 and puts the result into `eax`.
- **Registers:**  `rax` was `0xa` and is now `0x1e`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Coins+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 10 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555513c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3c               60                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558018
0x555555558018:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `2`. It calculates `rbx+rcx*4` and gets `0x555555558018`. That is the place that we call `Coins+8`. `eax` held 30 (in hex `0x1e`). The memory at `[rbx+rcx*4]` holds 30 (in hex `0x1e`). The processor calculates 30 + 30 = 60 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1e` and is now `0x3c`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Coins+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 14 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555513c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `3`. It calculates `rbx+rcx*4` and gets `0x55555555801c`. That is the place that we call `Coins+12`. `eax` held 60 (in hex `0x3c`). The memory at `[rbx+rcx*4]` holds 40 (in hex `0x28`). The processor calculates 60 + 40 = 100 and puts the result into `eax`.
- **Registers:**  `rax` was `0x3c` and is now `0x64`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Coins+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 18 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x3` and is now `0x4`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555513c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x96               150                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558020
0x555555558020:    0x32    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `4`. It calculates `rbx+rcx*4` and gets `0x555555558020`. That is the place that we call `Coins+16`. `eax` held 100 (in hex `0x64`). The memory at `[rbx+rcx*4]` holds 50 (in hex `0x32`). The processor calculates 100 + 50 = 150 and puts the result into `eax`.
- **Registers:**  `rax` was `0x64` and is now `0x96`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Coins+16`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 22 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x4` and is now `0x5`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555513c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x55555555513c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0xe8    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555513f     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558024
0x555555558024:    0xe8    0x03    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010` and `rcx` holds `5`. It calculates `rbx+rcx*4` and gets `0x555555558024`. That is the place that we call `Trap`. `eax` held 150 (in hex `0x96`). The memory at `[rbx+rcx*4]` holds 1000 (in hex `0x3e8`). The processor calculates 150 + 1000 = 1150 and puts the result into `eax`.
- **Registers:**  `rax` was `0x96` and is now `0x47e`. `rip` was `0x55555555513c` and is now `0x55555555513f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Trap`): `e8 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1000 (in hex `0x3e8`).

#### Step 26 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x55555555513f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rcx` was `0x5` and is now `0x6`. `rip` was `0x55555555513f` and is now `0x555555555141`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `6`, with the number `5`. Secretly it subtracts: 6 − 5 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555144`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Next+8>:    jle    0x55555555513c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555146     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555146`. The instruction is 2 bytes long (`7e f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 30, line 51: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555146 <main.main_Next+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555147     <main.main_Next+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555130    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555146` and is now `0x555555555147`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 30, line 52: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555147 <main.main_Next+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x323a634528b2247a
(gdb) x/24xb 0x555555558010
0x555555558010:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555147` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `beeps.asm`: the source code

```nasm
;
; FILE: beeps.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Pretends to make a sound.
;
; @details It uses r10 for its own work.
;
; @param   None
; @retval  None
;
Beep:
.Beep_Work:
  mov       r10d, 5                                             ; prepare the sound
.Beep_Next:
  dec       r10d                                                ; play a piece of it
  jnz       .Beep_Next                                          ; repeat until it is over
  ret                                                           ; return to caller

;
; @brief   Should beep three times and give 3.
;
; @details It never ends.
;
; @param   None
; @retval  eax  should be 3
;
main:
.main_Start:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       r10d, 0                                             ; no beep yet
.main_Next:
  call      Beep                                                ; make a sound
  inc       r10d                                                ; count it
  cmp       r10d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat until all are done
  mov       eax, r10d                                           ; load the count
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
| 12       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `Beep:`                                                   | The function `Beep` begins here. What it does: Pretends to make a sound. |
| 29       | `.Beep_Work:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Beep_Work`. |
| 30       | `mov r10d, 5`                                             | It puts the number 5 into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 31       | `.Beep_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Beep_Next`. |
| 32       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 33       | `jnz .Beep_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Beep_Next`. If no, it simply goes on with the next line. |
| 34       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Should beep three times and give 3. |
| 45       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `mov r10d, 0`                                             | It puts the number 0 into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 48       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 49       | `call Beep`                                               | It calls the function `Beep`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Beep`. When `Beep` is done, its `ret` comes back to the next line. What `Beep` does: Pretends to make a sound. |
| 50       | `inc r10d`                                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 51       | `cmp r10d, 3`                                             | It compares the number in `r10d` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 53       | `mov eax, r10d`                                           | It copies the number in `r10d` into `eax`. `r10d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 54       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 55       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 61       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `beeps` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK044
$ nasm -f elf64 beeps.asm
$ gcc beeps.o -o beeps
$ gdb -q ./beeps
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555513c in main ()
(gdb) x/i $rip
=> 0x55555555513c <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 44 beeps
```

#### Step 1 of 34, line 46: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555513c <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555140     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** `rsp` held `0x7fffffffe938`. The processor calculates 0x7fffffffe938 − 8 = 0x7fffffffe930 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe930`. `rip` was `0x55555555513c` and is now `0x555555555140`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 34, line 47: `mov r10d, 0`

*no beep yet*

```text
(gdb) x/i $rip
=> 0x555555555140 <main+4>:    mov    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555146     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** It puts the number `0` into `r10d`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555146`. The instruction is 6 bytes long (`41 ba 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 34, line 49: `call Beep`

*make a sound*

```text
(gdb) x/i $rip
=> 0x555555555146 <main.main_Next>:    call   0x555555555130 <Beep.Beep_Work>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555130     <Beep.Beep_Work>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555514b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Beep`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe930` and is now `0x7fffffffe928`. `rip` was `0x555555555146` and is now `0x555555555130`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe928`, holds `4b 51 55 55 55 55 00 00`. As a number that is `0x55555555514b`.

#### Step 4 of 34, line 30: `mov r10d, 5`

*prepare the sound*

```text
(gdb) x/i $rip
=> 0x555555555130 <Beep.Beep_Work>:    mov    r10d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It puts the number `5` into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x5`. `rip` was `0x555555555130` and is now `0x555555555136`. The instruction is 6 bytes long (`41 ba 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r10` was `0x5` and is now `0x4`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r10` was `0x4` and is now `0x3`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r10` was `0x3` and is now `0x2`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r10` was `0x2` and is now `0x1`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x55555555513b     <Beep.Beep_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555139` and is now `0x55555555513b`. The instruction is 2 bytes long (`75 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 34, line 34: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555513b <Beep.Beep_Next+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555514b     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555514b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe928` and is now `0x7fffffffe930`. `rip` was `0x55555555513b` and is now `0x55555555514b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe928`. There stood `4b 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 34, line 50: `inc r10d`

*count it*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+5>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555514e     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 34, line 51: `cmp r10d, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+8>:    cmp    r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555152     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555152`. The instruction is 4 bytes long (`41 83 fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 34, line 52: `jl .main_Next`

*repeat until all are done*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+12>:    jl     0x555555555146 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555146     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 34, line 49: `call Beep`

*make a sound*

```text
(gdb) x/i $rip
=> 0x555555555146 <main.main_Next>:    call   0x555555555130 <Beep.Beep_Work>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555130     <Beep.Beep_Work>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555514b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Beep`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe930` and is now `0x7fffffffe928`. `rip` was `0x555555555146` and is now `0x555555555130`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe928`, holds `4b 51 55 55 55 55 00 00`. As a number that is `0x55555555514b`.

#### Step 20 of 34, line 30: `mov r10d, 5`

*prepare the sound*

```text
(gdb) x/i $rip
=> 0x555555555130 <Beep.Beep_Work>:    mov    r10d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It puts the number `5` into `r10d`. That fills 4 bytes. Before, `r10d` held `1`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x5`. `rip` was `0x555555555130` and is now `0x555555555136`. The instruction is 6 bytes long (`41 ba 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r10` was `0x5` and is now `0x4`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r10` was `0x4` and is now `0x3`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r10` was `0x3` and is now `0x2`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r10` was `0x2` and is now `0x1`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555136     <Beep.Beep_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555139` and is now `0x555555555136`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x555555555136 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x555555555139     <Beep.Beep_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x555555555136` and is now `0x555555555139`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x555555555139 <Beep.Beep_Next+3>:    jne    0x555555555136 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe928     0x7fffffffe928       * rip    0x55555555513b     <Beep.Beep_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe928:    0x000055555555514b    0x0000000000000000
0x7fffffffe938:    0x00007ffff7c2a601    0x00007fffffffea20
0x7fffffffe948:    0x00007fffffffea68    0x00000001f7fc0000
0x7fffffffe958:    0x000055555555513c    0x00007fffffffe9a0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555139` and is now `0x55555555513b`. The instruction is 2 bytes long (`75 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 34, line 34: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555513b <Beep.Beep_Next+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555514b     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10247            [ CF PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555514b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe928` and is now `0x7fffffffe930`. `rip` was `0x55555555513b` and is now `0x55555555514b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe928`. There stood `4b 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 34, line 50: `inc r10d`

*count it*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Next+5>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555514e     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555514b` and is now `0x55555555514e`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 34, line 51: `cmp r10d, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+8>:    cmp    r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555152     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555152`. The instruction is 4 bytes long (`41 83 fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 34, line 52: `jl .main_Next`

*repeat until all are done*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Next+12>:    jl     0x555555555146 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea78     140737488349816        r12 0x7fffffffea68     140737488349800        es     0x0                0
  rsi 0x7fffffffea68     140737488349800        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9e0     0x7fffffffe9e0         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555146     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe940:    0x00007fffffffea20    0x00007fffffffea68
0x7fffffffe950:    0x00000001f7fc0000    0x000055555555513c
0x7fffffffe960:    0x00007fffffffe9a0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555146`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

This program goes on. But from here on it only repeats lines that you have already seen, with other numbers. So we stop here.

**3 lines did not run.** This program never comes there, because it repeats the same lines forever. You find the words for each line above:

`53` `mov eax, r10d`<br>`54` `add rsp, 8`<br>`55` `ret`

---

## `pointer.asm`: the source code

```nasm
;
; FILE: pointer.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Lives:
  dd        5                                                   ; lives of the player
Where:
  dq        Lives                                               ; address of the lives

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should load the lives over their address.
;
; @details It crashes.
;
; @param   None
; @retval  eax  should be 5
;
main:
.main_Start:
  mov       ecx, [Where]                                        ; load the address of the lives
  mov       eax, [rcx]                                          ; load the lives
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
| 14       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 21       | `Lives:`                                                  | A name for the memory that follows. In the code, `Lives` is the address of its first byte, and `[Lives]` is what lies there. |
| 22       | `dd 5`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Where:`                                                  | A name for the memory that follows. In the code, `Where` is the address of its first byte, and `[Where]` is what lies there. |
| 24       | `dq Lives`                                                | It writes a number into memory. `dq` means 8 bytes for each number. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                                   | The function `main` begins here. What it does: Should load the lives over their address. |
| 41       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 42       | `mov ecx, [Where]`                                        | It goes to the memory at the place that is called `Where`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 43       | `mov eax, [rcx]`                                          | It goes to the memory at the address in `rcx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 44       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 50       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `pointer` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK044
$ nasm -f elf64 pointer.asm
$ gcc pointer.o -o pointer
$ gdb -q ./pointer
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    ecx,DWORD PTR [rip+0x2ede]        # 0x555555558014
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 44 pointer
```

#### Step 1 of 2, line 42: `mov ecx, [Where]`

*load the address of the lives*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    ecx,DWORD PTR [rip+0x2ede]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x10    0x80    0x55    0x55
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x55558010         1431666704             r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea98     140737488349848        r12 0x7fffffffea88     140737488349832        es     0x0                0
  rsi 0x7fffffffea88     140737488349832        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea00     0x7fffffffea00         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555136     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00007ffff7c2a601    0x00007fffffffea40
0x7fffffffe968:    0x00007fffffffea88    0x00000001f7fc0000
0x7fffffffe978:    0x0000555555555130    0x00007fffffffe9c0
0x7fffffffe988:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558014
0x555555558014:    0x10    0x80    0x55    0x55
(gdb) x/12xb 0x555555558010
0x555555558010:    0x05    0x00    0x00    0x00    0x10    0x80    0x55    0x55
0x555555558018:    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Where`. It copies 4 bytes from the memory at `[Where]` into `ecx`. The number is `0x55558010`. Before, `ecx` held `0x55557df8`. That old number is gone now. The memory at `[Where]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x55558010`. `rip` was `0x555555555130` and is now `0x555555555136`. The instruction is 6 bytes long (`8b 0d de 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Where`): `10 80 55 55`. The lowest byte stands first. Reading does not change them. As a number that is `0x55558010`.

#### Step 2 of 2, line 43: `mov eax, [rcx]`

*load the lives*

```text
(gdb) x/i $rip
=> 0x555555555136 <main+6>:    mov    eax,DWORD PTR [rcx]
(gdb) x/4xb 0x55558010
Cannot access memory at address 0x55558010
(gdb) stepi
(gdb) info program
Last stopped for thread 1 (Thread 0x7ffff7fa3740 (LWP 88489)).
    Using the running image of child process 88489.
Program stopped at 0x555555555136.
It stopped with signal SIGSEGV, Segmentation fault.
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55558010         1431666704             r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea98     140737488349848        r12 0x7fffffffea88     140737488349832        es     0x0                0
  rsi 0x7fffffffea88     140737488349832        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea00     0x7fffffffea00         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958         rip    0x555555555136     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00007ffff7c2a601    0x00007fffffffea40
0x7fffffffe968:    0x00007fffffffea88    0x00000001f7fc0000
0x7fffffffe978:    0x0000555555555130    0x00007fffffffe9c0
0x7fffffffe988:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x55558010
Cannot access memory at address 0x55558010
(gdb) x/12xb 0x555555558010
0x555555558010:    0x05    0x00    0x00    0x00    0x10    0x80    0x55    0x55
0x555555558018:    0x55    0x55    0x00    0x00
```

- **What:** The instruction wants the memory at `0x55558010`. **The program crashes here.** The processor cannot do this step. The program has touched memory in a way that is not allowed. Linux sends it the signal `SIGSEGV`, a segmentation fault. The registers keep their numbers, and `rip` still points to this instruction. Compare this step with the text of the lesson: the mistake is on purpose.
- **Registers:**  `rip` is still `0x555555555136`. It still points to the same instruction. All other registers keep their numbers.
- **Flags:** No flag changes, because the step was not done. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step was not done. No byte in memory has changed.

This was the last step.

**One line did not run.** The program crashes before it comes there. You find the words for each line above:

`44` `ret`

---

## `tests.asm`: the source code

```nasm
;
; FILE: tests.asm
;
; DESCRIPTION:
; Tests the function Clamp with a list of examples.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; number of examples
SIZE                          equ 16                            ; bytes of one example

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
Text_Bad:
  db        "Clamp(%d) gives %d", 10, 0                         ; line for a mistake
Text_Done:
  db        "%d tests, %d mistakes", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   edi  the number
; @param   esi  the lower limit
; @param   edx  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, edi                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, esi                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, esi                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, edx                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, edx                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Compares every result with the one that we expect.
;
; @details An example has four numbers: input, two limits and the right answer.
;
; @param   None
; @retval  eax  how many mistakes
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rbx, [Examples]                                     ; load address of the first example
  mov       r12d, COUNT                                         ; load the number of examples
  mov       r13d, 0                                             ; no mistake yet
.main_Next:
  mov       edi, [rbx]                                          ; load the input
  mov       esi, [rbx+4]                                        ; load the lower limit
  mov       edx, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rdi, [Text_Bad]                                     ; load address of the line
  mov       esi, [rbx]                                          ; load the input
  mov       edx, eax                                            ; load the wrong answer
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
  lea       rdi, [Text_Done]                                    ; load address of the line
  mov       esi, COUNT                                          ; load the number of tests
  mov       edx, r13d                                           ; load the mistakes
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  mov       eax, r13d                                           ; load the mistakes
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `COUNT equ 5`                                             | It gives a number a name: `COUNT` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `SIZE equ 16`                                             | It gives a number a name: `SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Examples:`                                               | A name for the memory that follows. In the code, `Examples` is the address of its first byte, and `[Examples]` is what lies there. |
| 27       | `dd 50, 0, 100, 50`                                       | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 28       | `dd -1, 0, 100, 0`                                        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `dd 0, 0, 100, 0`                                         | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 30       | `dd 100, 0, 100, 100`                                     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 31       | `dd 101, 0, 100, 100`                                     | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 32       | `Text_Bad:`                                               | A name for the memory that follows. In the code, `Text_Bad` is the address of its first byte, and `[Text_Bad]` is what lies there. |
| 33       | `db "Clamp(%d) gives %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Done:`                                              | A name for the memory that follows. In the code, `Text_Done` is the address of its first byte, and `[Text_Done]` is what lies there. |
| 35       | `db "%d tests, %d mistakes", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Clamp:`                                                  | The function `Clamp` begins here. What it does: Keeps a number between two limits. |
| 54       | `.Clamp_Start:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Start`. |
| 55       | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 56       | `.Clamp_Lower:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Lower`. |
| 57       | `cmp eax, esi`                                            | It compares the number in `eax` (4 bytes) with the number in `esi`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 58       | `jge .Clamp_Upper`                                        | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Clamp_Upper`. If no, it simply goes on with the next line. |
| 59       | `mov eax, esi`                                            | It copies the number in `esi` into `eax`. `esi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `.Clamp_Upper:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Upper`. |
| 61       | `cmp eax, edx`                                            | It compares the number in `eax` (4 bytes) with the number in `edx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 62       | `jle .Clamp_Done`                                         | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Clamp_Done`. If no, it simply goes on with the next line. |
| 63       | `mov eax, edx`                                            | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 64       | `.Clamp_Done:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Done`. |
| 65       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `main:`                                                   | The function `main` begins here. What it does: Compares every result with the one that we expect. |
| 76       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 77       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 78       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `lea rbx, [Examples]`                                     | It works out the address of `Examples` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov r12d, COUNT`                                         | It puts the number `COUNT` (that is 5) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 82       | `mov r13d, 0`                                             | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 83       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 84       | `mov edi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 85       | `mov esi, [rbx+4]`                                        | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 86       | `mov edx, [rbx+8]`                                        | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 87       | `call Clamp`                                              | It calls the function `Clamp`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Clamp`. When `Clamp` is done, its `ret` comes back to the next line. What `Clamp` does: Keeps a number between two limits. |
| 88       | `cmp eax, [rbx+12]`                                       | It compares the number in `eax` (4 bytes) with the number in memory at the address in `rbx` plus 12. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `je .main_Good`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Good`. If no, it simply goes on with the next line. |
| 90       | `inc r13d`                                                | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 91       | `lea rdi, [Text_Bad]`                                     | It works out the address of `Text_Bad` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `mov esi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 93       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 95       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 96       | `.main_Good:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Good`. |
| 97       | `add rbx, SIZE`                                           | It adds the number `SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 98       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 99       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 100      | `lea rdi, [Text_Done]`                                    | It works out the address of `Text_Done` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `mov esi, COUNT`                                          | It puts the number `COUNT` (that is 5) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 102      | `mov edx, r13d`                                           | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 103      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 104      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 105      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 106      | `mov eax, r13d`                                           | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 107      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 116      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `tests` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK044
$ nasm -f elf64 tests.asm
$ gcc tests.o -o tests
$ gdb -q ./tests
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555514f in main ()
(gdb) x/i $rip
=> 0x55555555514f <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 44 tests
```

#### Step 1 of 100, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514f <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x555555555150     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
0x7fffffffe8e0:    0x00007fffffffe920    0x00007ffff7fe2d46
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8b8` becomes `0x7fffffffe8b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8b0`. `rip` was `0x55555555514f` and is now `0x555555555150`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 100, line 78: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a8     0x7fffffffe8a8       * rip    0x555555555152     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
0x7fffffffe8d8:    0x000055555555514f    0x00007fffffffe920
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8b0` becomes `0x7fffffffe8a8`. Then the number `0x7fffffffe9e8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8b0` and is now `0x7fffffffe8a8`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8a8`, holds `e8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9e8`.

#### Step 3 of 100, line 79: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555152 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555154     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8a8` becomes `0x7fffffffe8a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8a8` and is now `0x7fffffffe8a0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 100, line 80: `lea rbx, [Examples]`

*load address of the first example*

```text
(gdb) x/i $rip
=> 0x555555555154 <main+5>:    lea    rbx,[rip+0x2eb5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555515b     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Examples`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 1d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 100, line 81: `mov r12d, COUNT`

*load the number of examples*

```text
(gdb) x/i $rip
=> 0x55555555515b <main+12>:    mov    r12d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688      * r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555161     <main+18>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It puts the number `5` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe9e8` (with a sign that is -5656). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9e8` and is now `0x5`. `rip` was `0x55555555515b` and is now `0x555555555161`. The instruction is 6 bytes long (`41 bc 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 100, line 82: `mov r13d, 0`

*no mistake yet*

```text
(gdb) x/i $rip
=> 0x555555555161 <main+18>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672      * r13 0x0                0                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x555555555161` and is now `0x555555555167`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 100, line 84: `mov edi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe9e8     140737488349672        r13 0x0                0                      fs     0x0                0
* rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555169     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558010
0x555555558010:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Examples`. It copies 4 bytes from the memory at `[rbx]` into `edi`. The number is 50 (in hex `0x32`). Before, `edi` held `1`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x32`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`8b 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Examples`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 8 of 100, line 85: `mov esi, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+2>:    mov    esi,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9f8     140737488349688        r12 0x5                5                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x4` and gets `0x555555558014`. That is the place that we call `Examples+4`. It copies 4 bytes from the memory at `[rbx+4]` into `esi`. The number is `0`. Before, `esi` held `0xffffe9e8` (with a sign that is -5656). That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9e8` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 73 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Examples+4`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 9 of 100, line 86: `mov edx, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516f     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558018
0x555555558018:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x8` and gets `0x555555558018`. That is the place that we call `Examples+8`. It copies 4 bytes from the memory at `[rbx+8]` into `edx`. The number is 100 (in hex `0x64`). Before, `edx` held `0xffffe9f8` (with a sign that is -5640). That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffe9f8` and is now `0x64`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Examples+8`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 10 of 100, line 87: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+8>:    call   0x555555555140 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555140     <Clamp.Clamp_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555174`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe898`. `rip` was `0x55555555516f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe898`, holds `74 51 55 55 55 55 00 00`. As a number that is `0x555555555174`.

#### Step 11 of 100, line 55: `mov eax, edi`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Clamp.Clamp_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555142     <Clamp.Clamp_Lower>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 50 (in hex `0x32`). Before, `eax` held `0xf7e19de8`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x32`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 100, line 57: `cmp eax, esi`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555142 <Clamp.Clamp_Lower>:    cmp    eax,esi
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555144     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 50 (in hex `0x32`), with `esi`, which holds `0`. Secretly it subtracts: 50 − 0 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555144`. The instruction is 2 bytes long (`39 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x555555555144 <Clamp.Clamp_Lower+2>:    jge    0x555555555148 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555148     <Clamp.Clamp_Upper>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 100, line 61: `cmp eax, edx`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x555555555148 <Clamp.Clamp_Upper>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514a     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 50 (in hex `0x32`), with `edx`, which holds 100 (in hex `0x64`). Secretly it subtracts: 50 − 100 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x55555555514a <Clamp.Clamp_Upper+2>:    jle    0x55555555514e <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514e     <Clamp.Clamp_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514e <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555174     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555174`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555514e` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `74 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 100, line 88: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+13>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555177     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0xc` and gets `0x55555555801c`. That is the place that we call `Examples+12`. `cmp` compares `eax`, which holds 50 (in hex `0x32`), with the memory at `[rbx+12]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 50 − 50 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Examples+12`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 18 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555192     <main.main_Good+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `rbx` held `0x555555558010`. The processor calculates 0x555555558010 + 16 = 0x555555558020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558020`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                  * r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555195     <main.main_Good+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x555555555192` and is now `0x555555555195`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Good+7>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 100, line 84: `mov edi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558020
0x555555558020:    0xff    0xff    0xff    0xff
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555169     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558020
0x555555558020:    0xff    0xff    0xff    0xff
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. That is the address: `0x555555558020`. That is the place that we call `Examples+16`. It copies 4 bytes from the memory at `[rbx]` into `edi`. The number is `0xffffffff` (with a sign that is -1). Before, `edi` held 50 (in hex `0x32`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x32` and is now `0xffffffff`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`8b 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Examples+16`): `ff ff ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xffffffff` (with a sign that is -1).

#### Step 23 of 100, line 85: `mov esi, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+2>:    mov    esi,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558024
0x555555558024:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0x4` and gets `0x555555558024`. That is the place that we call `Examples+20`. It copies 4 bytes from the memory at `[rbx+4]` into `esi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 73 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Examples+20`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 24 of 100, line 86: `mov edx, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516f     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558028
0x555555558028:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0x8` and gets `0x555555558028`. That is the place that we call `Examples+24`. It copies 4 bytes from the memory at `[rbx+8]` into `edx`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Examples+24`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 25 of 100, line 87: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+8>:    call   0x555555555140 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555140     <Clamp.Clamp_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555174`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe898`. `rip` was `0x55555555516f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe898`, holds `74 51 55 55 55 55 00 00`. As a number that is `0x555555555174`.

#### Step 26 of 100, line 55: `mov eax, edi`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Clamp.Clamp_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555142     <Clamp.Clamp_Lower>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `0xffffffff` (with a sign that is -1). Before, `eax` held 50 (in hex `0x32`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x32` and is now `0xffffffff`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 100, line 57: `cmp eax, esi`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555142 <Clamp.Clamp_Lower>:    cmp    eax,esi
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555144     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with `esi`, which holds `0`. Secretly it subtracts: -1 − 0 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555144`. The instruction is 2 bytes long (`39 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x555555555144 <Clamp.Clamp_Lower+2>:    jge    0x555555555148 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555146     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555146`. The instruction is 2 bytes long (`7d 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 100, line 59: `mov eax, esi`

*take the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555146 <Clamp.Clamp_Lower+4>:    mov    eax,esi
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555148     <Clamp.Clamp_Upper>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `esi` into `eax`. The number is `0`. Before, `eax` held `0xffffffff` (with a sign that is -1). That old number is gone now. `esi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`89 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 100, line 61: `cmp eax, edx`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x555555555148 <Clamp.Clamp_Upper>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514a     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds `0`, with `edx`, which holds 100 (in hex `0x64`). Secretly it subtracts: 0 − 100 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x55555555514a <Clamp.Clamp_Upper+2>:    jle    0x55555555514e <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514e     <Clamp.Clamp_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514e <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555174     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555174`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555514e` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `74 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 100, line 88: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+13>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555177     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0xc` and gets `0x55555555802c`. That is the place that we call `Examples+28`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+12]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555802c` (`Examples+28`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 34 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555192     <main.main_Good+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `rbx` held `0x555555558020`. The processor calculates 0x555555558020 + 16 = 0x555555558030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558020` and is now `0x555555558030`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                  * r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555195     <main.main_Good+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x555555555192` and is now `0x555555555195`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Good+7>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0xffffffff         4294967295             r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 100, line 84: `mov edi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558030
0x555555558030:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555169     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558030
0x555555558030:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Examples+32`. It copies 4 bytes from the memory at `[rbx]` into `edi`. The number is `0`. Before, `edi` held `0xffffffff` (with a sign that is -1). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0xffffffff` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`8b 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Examples+32`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 39 of 100, line 85: `mov esi, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+2>:    mov    esi,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558034
0x555555558034:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558034
0x555555558034:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x4` and gets `0x555555558034`. That is the place that we call `Examples+36`. It copies 4 bytes from the memory at `[rbx+4]` into `esi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 73 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558034` (`Examples+36`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 40 of 100, line 86: `mov edx, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558038
0x555555558038:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516f     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558038
0x555555558038:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Examples+40`. It copies 4 bytes from the memory at `[rbx+8]` into `edx`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Examples+40`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 41 of 100, line 87: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+8>:    call   0x555555555140 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555140     <Clamp.Clamp_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555174`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe898`. `rip` was `0x55555555516f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe898`, holds `74 51 55 55 55 55 00 00`. As a number that is `0x555555555174`.

#### Step 42 of 100, line 55: `mov eax, edi`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Clamp.Clamp_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555142     <Clamp.Clamp_Lower>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 100, line 57: `cmp eax, esi`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555142 <Clamp.Clamp_Lower>:    cmp    eax,esi
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555144     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds `0`, with `esi`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555144`. The instruction is 2 bytes long (`39 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x555555555144 <Clamp.Clamp_Lower+2>:    jge    0x555555555148 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555148     <Clamp.Clamp_Upper>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 100, line 61: `cmp eax, edx`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x555555555148 <Clamp.Clamp_Upper>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514a     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds `0`, with `edx`, which holds 100 (in hex `0x64`). Secretly it subtracts: 0 − 100 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x55555555514a <Clamp.Clamp_Upper+2>:    jle    0x55555555514e <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514e     <Clamp.Clamp_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514e <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555174     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555174`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555514e` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `74 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 48 of 100, line 88: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+13>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555555803c
0x55555555803c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555177     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x55555555803c
0x55555555803c:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0xc` and gets `0x55555555803c`. That is the place that we call `Examples+44`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+12]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803c` (`Examples+44`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 49 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555192     <main.main_Good+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `rbx` held `0x555555558030`. The processor calculates 0x555555558030 + 16 = 0x555555558040 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558040`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                  * r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555195     <main.main_Good+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x555555555192` and is now `0x555555555195`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Good+7>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 100, line 84: `mov edi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558040
0x555555558040:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555169     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558040
0x555555558040:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558040`. That is the address: `0x555555558040`. That is the place that we call `Examples+48`. It copies 4 bytes from the memory at `[rbx]` into `edi`. The number is 100 (in hex `0x64`). Before, `edi` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x0` and is now `0x64`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`8b 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558040` (`Examples+48`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 54 of 100, line 85: `mov esi, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+2>:    mov    esi,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558044
0x555555558044:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558044
0x555555558044:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558040`. It calculates `rbx+0x4` and gets `0x555555558044`. That is the place that we call `Examples+52`. It copies 4 bytes from the memory at `[rbx+4]` into `esi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 73 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558044` (`Examples+52`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 55 of 100, line 86: `mov edx, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558048
0x555555558048:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516f     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558048
0x555555558048:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558040`. It calculates `rbx+0x8` and gets `0x555555558048`. That is the place that we call `Examples+56`. It copies 4 bytes from the memory at `[rbx+8]` into `edx`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558048` (`Examples+56`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 56 of 100, line 87: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+8>:    call   0x555555555140 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555140     <Clamp.Clamp_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555174`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe898`. `rip` was `0x55555555516f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe898`, holds `74 51 55 55 55 55 00 00`. As a number that is `0x555555555174`.

#### Step 57 of 100, line 55: `mov eax, edi`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Clamp.Clamp_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555142     <Clamp.Clamp_Lower>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 100, line 57: `cmp eax, esi`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555142 <Clamp.Clamp_Lower>:    cmp    eax,esi
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555144     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with `esi`, which holds `0`. Secretly it subtracts: 100 − 0 = 100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555144`. The instruction is 2 bytes long (`39 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x555555555144 <Clamp.Clamp_Lower+2>:    jge    0x555555555148 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555148     <Clamp.Clamp_Upper>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 100, line 61: `cmp eax, edx`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x555555555148 <Clamp.Clamp_Upper>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514a     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with `edx`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x55555555514a <Clamp.Clamp_Upper+2>:    jle    0x55555555514e <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514e     <Clamp.Clamp_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514e <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555174     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555174`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555514e` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `74 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 100, line 88: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+13>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555555804c
0x55555555804c:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555177     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x55555555804c
0x55555555804c:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558040`. It calculates `rbx+0xc` and gets `0x55555555804c`. That is the place that we call `Examples+60`. `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the memory at `[rbx+12]`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555804c` (`Examples+60`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 64 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x2                2                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555192     <main.main_Good+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `rbx` held `0x555555558040`. The processor calculates 0x555555558040 + 16 = 0x555555558050 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558040` and is now `0x555555558050`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                  * r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555195     <main.main_Good+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555555192` and is now `0x555555555195`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Good+7>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x64               100                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555167     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 100, line 84: `mov edi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next>:    mov    edi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558050
0x555555558050:    0x65    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555169     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558050
0x555555558050:    0x65    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. That is the address: `0x555555558050`. That is the place that we call `Examples+64`. It copies 4 bytes from the memory at `[rbx]` into `edi`. The number is 101 (in hex `0x65`). Before, `edi` held 100 (in hex `0x64`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x64` and is now `0x65`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`8b 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Examples+64`): `65 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 101 (in hex `0x65`).

#### Step 69 of 100, line 85: `mov esi, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+2>:    mov    esi,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558054
0x555555558054:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516c     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558054
0x555555558054:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. It calculates `rbx+0x4` and gets `0x555555558054`. That is the place that we call `Examples+68`. It copies 4 bytes from the memory at `[rbx+4]` into `esi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`8b 73 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558054` (`Examples+68`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 70 of 100, line 86: `mov edx, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+5>:    mov    edx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558058
0x555555558058:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555516f     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558058
0x555555558058:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. It calculates `rbx+0x8` and gets `0x555555558058`. That is the place that we call `Examples+72`. It copies 4 bytes from the memory at `[rbx+8]` into `edx`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`8b 53 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558058` (`Examples+72`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 71 of 100, line 87: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+8>:    call   0x555555555140 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555140     <Clamp.Clamp_Start>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555174`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe898`. `rip` was `0x55555555516f` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe898`, holds `74 51 55 55 55 55 00 00`. As a number that is `0x555555555174`.

#### Step 72 of 100, line 55: `mov eax, edi`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Clamp.Clamp_Start>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555142     <Clamp.Clamp_Lower>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 101 (in hex `0x65`). Before, `eax` held 100 (in hex `0x64`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x64` and is now `0x65`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 100, line 57: `cmp eax, esi`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x555555555142 <Clamp.Clamp_Lower>:    cmp    eax,esi
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555144     <Clamp.Clamp_Lower+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with `esi`, which holds `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555144`. The instruction is 2 bytes long (`39 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x555555555144 <Clamp.Clamp_Lower+2>:    jge    0x555555555148 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555555148     <Clamp.Clamp_Upper>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555148`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 100, line 61: `cmp eax, edx`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x555555555148 <Clamp.Clamp_Upper>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514a     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with `edx`, which holds 100 (in hex `0x64`). Secretly it subtracts: 101 − 100 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x55555555514a <Clamp.Clamp_Upper+2>:    jle    0x55555555514e <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514c     <Clamp.Clamp_Upper+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514a` and is now `0x55555555514c`. The instruction is 2 bytes long (`7e 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 100, line 63: `mov eax, edx`

*take the upper limit*

```text
(gdb) x/i $rip
=> 0x55555555514c <Clamp.Clamp_Upper+4>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x55555555514e     <Clamp.Clamp_Done>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x0000555555555174    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held 101 (in hex `0x65`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x65` and is now `0x64`. `rip` was `0x55555555514c` and is now `0x55555555514e`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514e <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555174     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555174`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x55555555514e` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `74 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 100, line 88: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+13>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555555805c
0x55555555805c:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555177     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x55555555805c
0x55555555805c:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558050`. It calculates `rbx+0xc` and gets `0x55555555805c`. That is the place that we call `Examples+76`. `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the memory at `[rbx+12]`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555177`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555805c` (`Examples+76`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 80 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558050     93824992247888         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555177` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555192     <main.main_Good+4>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `rbx` held `0x555555558050`. The processor calculates 0x555555558050 + 16 = 0x555555558060 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558050` and is now `0x555555558060`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                  * r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555195     <main.main_Good+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555555192` and is now `0x555555555195`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Good+7>:    jne    0x555555555167 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x65               101                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555197     <main.main_Good+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555195` and is now `0x555555555197`. The instruction is 2 bytes long (`75 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 100, line 100: `lea rdi, [Text_Done]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Good+9>:    lea    rdi,[rip+0x2ed6]        # 0x555555558074
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
* rdi 0x555555558074     93824992247924         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555519e     <main.main_Good+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558074` goes into `rdi`. This is the address of `Text_Done`.
- **Registers:**  `rdi` was `0x65` and is now `0x555555558074`. `rip` was `0x555555555197` and is now `0x55555555519e`. The instruction is 7 bytes long (`48 8d 3d d6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 100, line 101: `mov esi, COUNT`

*load the number of tests*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Good+16>:    mov    esi,0x5
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x0                0                      es     0x0                0
* rsi 0x5                5                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558074     93824992247924         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x5555555551a3     <main.main_Good+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It puts the number `5` into `esi`. That fills 4 bytes. Before, `esi` held `0`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x0` and is now `0x5`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`be 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 100, line 102: `mov edx, r13d`

*load the mistakes*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <main.main_Good+21>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5                5                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558074     93824992247924         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x5555555551a6     <main.main_Good+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `0`. Before, `edx` held 100 (in hex `0x64`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x64` and is now `0x0`. `rip` was `0x5555555551a3` and is now `0x5555555551a6`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 100, line 103: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Good+24>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5                5                      r13 0x0                0                      fs     0x0                0
  rdi 0x555555558074     93824992247924         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x5555555551a8     <main.main_Good+26>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 100 (in hex `0x64`).
- **Registers:**  `rax` was `0x64` and is now `0x0`. `rip` was `0x5555555551a6` and is now `0x5555555551a8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 100, line 104: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Good+26>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551ad
(gdb) continue
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558060     93824992247904       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x3                3                      r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x5555555551ad     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x555555557dc0` and is now `0x0`. `rsi` was `0x5` and is now `0x3`. `rdi` was `0x555555558074` and is now `0x7fffffffe6c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551a8` and is now `0x5555555551ad`. The instruction is 5 bytes long (`e8 83 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 100, line 106: `mov eax, r13d`

*load the mistakes*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main.main_Pop_Registers>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x3                3                      r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x5555555551b0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `0`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x5555555551ad` and is now `0x5555555551b0`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 100, line 107: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Pop_Registers+3>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x3                3                    * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8a8     0x7fffffffe8a8       * rip    0x5555555551b2     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a8:    0x00007fffffffe9e8    0x0000000000000000
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
0x7fffffffe8d8:    0x000055555555514f    0x00007fffffffe920
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe8a0` becomes `0x7fffffffe8a8`.
- **Registers:**  `rsp` was `0x7fffffffe8a0` and is now `0x7fffffffe8a8`. `r13` was `0x0` and is now `0x1`. `rip` was `0x5555555551b0` and is now `0x5555555551b2`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8a0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 91 of 100, line 108: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Pop_Registers+5>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558060     93824992247904         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b0     0x7fffffffe8b0       * rip    0x5555555551b4     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
0x7fffffffe8e0:    0x00007fffffffe920    0x00007ffff7fe2d46
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9e8`. Then `rsp` becomes 8 larger: `0x7fffffffe8a8` becomes `0x7fffffffe8b0`.
- **Registers:**  `rsp` was `0x7fffffffe8a8` and is now `0x7fffffffe8b0`. `r12` was `0x0` and is now `0x7fffffffe9e8`. `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8a8`. There stood `e8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 92 of 100, line 109: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <main.main_Pop_Registers+7>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8b8     0x7fffffffe8b8       * rip    0x5555555551b5     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8b8:    0x00007ffff7c2a601    0x00007fffffffe9a0
0x7fffffffe8c8:    0x00007fffffffe9e8    0x00000001f7fc0000
0x7fffffffe8d8:    0x000055555555514f    0x00007fffffffe920
0x7fffffffe8e8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe8b0` becomes `0x7fffffffe8b8`.
- **Registers:**  `rbx` was `0x555555558060` and is now `0x0`. `rsp` was `0x7fffffffe8b0` and is now `0x7fffffffe8b8`. `rip` was `0x5555555551b4` and is now `0x5555555551b5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 93 of 100, line 110: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <main.main_Pop_Registers+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9e8     140737488349672        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8c0     0x7fffffffe8c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
0x7fffffffe8e0:    0x00007fffffffe920    0x00007ffff7fe2d46
0x7fffffffe8f0:    0x0000000000000000    0x067ee83cf984cbed
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8b8` and is now `0x7fffffffe8c0`. `rip` was `0x5555555551b5` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+40
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 94 of 100, line 89: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Next+16>:    je     0x55555555518e <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555179     <main.main_Next+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`74 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 100, line 90: `inc r13d`

*count the mistake*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+18>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                    * r13 0x1                1                      fs     0x0                0
  rdi 0x32               50                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555517c     <main.main_Next+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x555555555179` and is now `0x55555555517c`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 100, line 91: `lea rdi, [Text_Bad]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Next+21>:    lea    rdi,[rip+0x2edd]        # 0x555555558060
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558060     93824992247904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555183     <main.main_Next+28>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rdi`. This is the address of `Text_Bad`.
- **Registers:**  `rdi` was `0x32` and is now `0x555555558060`. `rip` was `0x55555555517c` and is now `0x555555555183`. The instruction is 7 bytes long (`48 8d 3d dd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 100, line 92: `mov esi, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Next+28>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x64               100                    r12 0x5                5                      es     0x0                0
* rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558060     93824992247904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555185     <main.main_Next+30>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
(gdb) x/4xb 0x555555558010
0x555555558010:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Examples`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is 50 (in hex `0x32`). Before, `esi` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x0` and is now `0x32`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Examples`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 98 of 100, line 93: `mov edx, eax`

*load the wrong answer*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+30>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x32               50                     r12 0x5                5                      es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558060     93824992247904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555187     <main.main_Next+32>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x64` and is now `0x32`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 100, line 94: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x5                5                      es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558060     93824992247904         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x555555555189     <main.main_Next+34>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 50 (in hex `0x32`).
- **Registers:**  `rax` was `0x32` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 100, line 95: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+34>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 5 at 0x55555555518e
(gdb) continue
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6c0     140737488348864        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe960     0x7fffffffe960         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x55555555518e     <main.main_Good>    gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9e8
0x7fffffffe8b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe8c0:    0x00007fffffffe9a0    0x00007fffffffe9e8
0x7fffffffe8d0:    0x00000001f7fc0000    0x000055555555514f
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x32` and is now `0x0`. `rsi` was `0x32` and is now `0x2`. `rdi` was `0x555555558060` and is now `0x7fffffffe6c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

---

## More Programs

The extra book [32-bugs.pdf](../textbook/steps/32-bugs.pdf) shows the steps of the other programs of this chapter, too: `beeps_fixed` (53), `counted` (26), `half` (4), `half_fixed` (4), `highest` (22), `highest_fixed` (21), `pointer_fixed` (3), `price` (5), `price_fixed` (4), `twins` (42), `twins_fixed` (18).

[Back to Week 44](WEEK044.md)
