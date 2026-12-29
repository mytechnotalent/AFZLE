# Week 23a: Every Line and Every Step in GDB

This is the second notebook of [Week 23](WEEK023.md), *Debugging with GDB: Breakpoints, Registers, Memory and Crashes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `boxes.asm`: the source code

```nasm
;
; FILE: boxes.asm
;
; DESCRIPTION:
; A short program to look into with the debugger.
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
Number:
  dd        1000                                                ; a number in memory

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves some numbers.
;
; @details Nothing appears on the screen. The debugger shows everything.
;
; @param   None
; @retval  eax  the result
;
main:
.main_Start:
  mov       eax, 40                                             ; put 40 into eax
  mov       ecx, 2                                              ; put 2 into ecx
  add       eax, ecx                                            ; add both
  push      rax                                                 ; put the result on the stack
  add       [Number], eax                                       ; add it to the number in memory
  xor       eax, eax                                            ; clear eax
  pop       rax                                                 ; get the result back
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
| 21       | `Number:`                                                 | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 22       | `dd 1000`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 28       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 38       | `main:`                                                   | The function `main` begins here. What it does: Moves some numbers. |
| 39       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 40       | `mov eax, 40`                                             | It puts the number 40 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 41       | `mov ecx, 2`                                              | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 42       | `add eax, ecx`                                            | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 43       | `push rax`                                                | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 44       | `add [Number], eax`                                       | It adds the number in `eax` to the memory at the place that is called `Number` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 45       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `pop rax`                                                 | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 47       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 53       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `boxes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK023
$ nasm -f elf64 boxes.asm
$ gcc boxes.o -o boxes
$ gdb -q ./boxes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x28
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 23 boxes
```

#### Step 1 of 8, line 40: `mov eax, 40`

*put 40 into eax*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x28
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555135     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe8    0x03    0x00    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x28`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 8, line 41: `mov ecx, 2`

*put 2 into ecx*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    mov    ecx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe8    0x03    0x00    0x00
```

- **What:** It puts the number `2` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557df8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x2`. `rip` was `0x555555555135` and is now `0x55555555513a`. The instruction is 5 bytes long (`b9 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 8, line 42: `add eax, ecx`

*add both*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe8    0x03    0x00    0x00
```

- **What:** `eax` held 40 (in hex `0x28`). `ecx` holds `2`. The processor calculates 40 + 2 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x28` and is now `0x2a`. `rip` was `0x55555555513a` and is now `0x55555555513c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 8, line 43: `push rax`

*put the result on the stack*

```text
(gdb) x/i $rip
=> 0x55555555513c <main+12>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555513d     <main+13>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x000000000000002a    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number 42 (in hex `0x2a`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555513c` and is now `0x55555555513d`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `2a 00 00 00 00 00 00 00`. As a number that is 42 (in hex `0x2a`).

#### Step 5 of 8, line 44: `add [Number], eax`

*add it to the number in memory*

```text
(gdb) x/i $rip
=> 0x55555555513d <main+13>:    add    DWORD PTR [rip+0x2ecd],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xe8    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555143     <main+19>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x000000000000002a    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x12    0x04    0x00    0x00
(gdb) x/4xb 0x555555558010
0x555555558010:    0x12    0x04    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. The memory at `[Number]` held 1000 (in hex `0x3e8`). `eax` holds 42 (in hex `0x2a`). The processor calculates 1000 + 42 = 1042 and puts the result into the memory at `[Number]`.
- **Registers:**  `rip` was `0x55555555513d` and is now `0x555555555143`. The instruction is 6 bytes long (`01 05 cd 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Number`) were `e8 03 00 00` and are now `12 04 00 00`. The lowest byte stands first. As a number that is 1042 (in hex `0x412`).

#### Step 6 of 8, line 45: `xor eax, eax`

*clear eax*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555145     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x000000000000002a    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x12    0x04    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 42 (in hex `0x2a`).
- **Registers:**  `rax` was `0x2a` and is now `0x0`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 8, line 46: `pop rax`

*get the result back*

```text
(gdb) x/i $rip
=> 0x555555555145 <main+21>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555146     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/4xb 0x555555558010
0x555555558010:    0x12    0x04    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 42 (in hex `0x2a`). Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rax` was `0x0` and is now `0x2a`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555145` and is now `0x555555555146`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `2a 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 8 of 8, line 47: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555146 <main+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x527bff5bdd86275b
(gdb) x/4xb 0x555555558010
0x555555558010:    0x12    0x04    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555146` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [18-debugger.pdf](../textbook/steps/18-debugger.pdf) shows the steps of the other programs of this chapter, too: `found` (7), `hunt` (7), `nowhere` (2).

[Back to Week 23](WEEK023.md)
