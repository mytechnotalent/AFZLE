# Week 16a: Every Line and Every Step in GDB

This is the second notebook of [Week 16](WEEK016.md), *Your First Program: Watching the Processor Work in GDB*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 15a](../WEEK015/WEEK015a.md) has stopped. There you also find the source code of `copy`, and the way into `gdb`.

#### Step 3 of 4, line 32: `mov ecx, 99`

*put 99 into ecx*

```text
(gdb) x/i $rip
=> 0x555555555137 <main+7>:    mov    ecx,0x63
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x63               99                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It puts the number 99 (in hex `0x63`) into `ecx`. That fills 4 bytes. Before, `ecx` held 30 (in hex `0x1e`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1e` and is now `0x63`. `rip` was `0x555555555137` and is now `0x55555555513c`. The instruction is 5 bytes long (`b9 63 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 4, line 33: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555513c <main+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x63               99                     r11 0x203              515                    ds     0x0                0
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
0x7fffffffea00:    0x0000000000000000    0xf80933d82677726e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555513c` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `swap.asm`: the source code

```nasm
;
; FILE: swap.asm
;
; DESCRIPTION:
; Swaps the numbers of two boxes with the help of a third box.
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
; @brief   Swaps eax and ecx.
;
; @details The box edx keeps one number safe during the swap.
;
; @param   None
; @retval  eax  the number that was in ecx
;
main:
.main_Start:
  mov       eax, 10                                             ; put 10 into eax
  mov       ecx, 20                                             ; put 20 into ecx
  mov       edx, eax                                            ; keep a copy of eax in edx
  mov       eax, ecx                                            ; copy ecx into eax
  mov       ecx, edx                                            ; copy the kept number into ecx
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
| 28       | `main:`                                                   | The function `main` begins here. What it does: Swaps eax and ecx. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 10`                                             | It puts the number 10 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 20`                                             | It puts the number 20 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 33       | `mov eax, ecx`                                            | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `mov ecx, edx`                                            | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 35       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 41       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `swap` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK016
$ nasm -f elf64 swap.asm
$ gcc swap.o -o swap
$ gdb -q ./swap
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0xa
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 16 swap
```

#### Step 1 of 6, line 30: `mov eax, 10`

*put 10 into eax*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0xa
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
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
```

- **What:** It puts the number 10 (in hex `0xa`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xa`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 6, line 31: `mov ecx, 20`

*put 20 into ecx*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x14               20                     r11 0x203              515                    ds     0x0                0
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
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557df8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557df8` and is now `0x14`. `rip` was `0x555555555135` and is now `0x55555555513a`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 6, line 32: `mov edx, eax`

*keep a copy of eax in edx*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x203              515                    ds     0x0                0
* rdx 0xa                10                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0xa`. `rip` was `0x55555555513a` and is now `0x55555555513c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 6, line 33: `mov eax, ecx`

*copy ecx into eax*

```text
(gdb) x/i $rip
=> 0x55555555513c <main+12>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x14               20                     r11 0x203              515                    ds     0x0                0
  rdx 0xa                10                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555513e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x14`. `rip` was `0x55555555513c` and is now `0x55555555513e`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 6, line 34: `mov ecx, edx`

*copy the kept number into ecx*

```text
(gdb) x/i $rip
=> 0x55555555513e <main+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xa                10                     r11 0x203              515                    ds     0x0                0
  rdx 0xa                10                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555140     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is 10 (in hex `0xa`). Before, `ecx` held 20 (in hex `0x14`). That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x14` and is now `0xa`. `rip` was `0x55555555513e` and is now `0x555555555140`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 6, line 35: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555140 <main+16>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xa                10                     r11 0x203              515                    ds     0x0                0
  rdx 0xa                10                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x52bf0f391f84901b
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555140` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 3 to 4 of the 4 steps of `copy`.** You find all of them in the extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf).

---

## More Programs

The extra book [12-first-program.pdf](../textbook/steps/12-first-program.pdf) shows the steps of the other programs of this chapter, too: `birthday` (2), `chain` (4), `fixed` (3), `long` (7), `round` (8), `trace` (6).

[Back to Week 16](WEEK016.md)
