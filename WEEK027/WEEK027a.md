# Week 27a: Every Line and Every Step in GDB

This is the second notebook of [Week 27](WEEK027.md), *Dividing: div, idiv, Remainders and Division by Zero*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 26a](../WEEK026/WEEK026a.md) has stopped. There you also find the source code of `wide`, and the way into `gdb`.

#### Step 23 of 24, line 74: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555196` and is now `0x55555555519a`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 24 of 24, line 75: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519a <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x5310f39109581347
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555519a` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `clock.asm`: the source code

```nasm
;
; FILE: clock.asm
;
; DESCRIPTION:
; Turns seconds into hours, minutes and seconds.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SECONDS                       equ 7384                          ; time to show
SIXTY                         equ 60                            ; seconds in a minute

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d:%02d:%02d", 10, 0                               ; line for a time

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides twice and uses what is left over.
;
; @details ebx keeps the seconds, r12d keeps the minutes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
.main_Seconds:
  mov       eax, SECONDS                                        ; load the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, SIXTY                                          ; load 60
  div       ecx                                                 ; divide, eax is minutes
  mov       ebx, edx                                            ; keep the seconds left over
.main_Minutes:
  xor       edx, edx                                            ; clear the upper half again
  div       ecx                                                 ; divide, eax is hours
  mov       r12d, edx                                           ; keep the minutes left over
.main_Show:
  mov       esi, eax                                            ; load the hours
  mov       edx, r12d                                           ; load the minutes
  mov       ecx, ebx                                            ; load the seconds
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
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
| 18       | `SECONDS equ 7384`                                        | It gives a number a name: `SECONDS` means `7384` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `SIXTY equ 60`                                            | It gives a number a name: `SIXTY` means `60` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "%d:%02d:%02d", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `main:`                                                   | The function `main` begins here. What it does: Divides twice and uses what is left over. |
| 44       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 45       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `.main_Seconds:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Seconds`. |
| 49       | `mov eax, SECONDS`                                        | It puts the number `SECONDS` (that is 7384) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 51       | `mov ecx, SIXTY`                                          | It puts the number `SIXTY` (that is 60) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 52       | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 53       | `mov ebx, edx`                                            | It copies the number in `edx` into `ebx`. `edx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 54       | `.main_Minutes:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Minutes`. |
| 55       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 56       | `div ecx`                                                 | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 57       | `mov r12d, edx`                                           | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 58       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 59       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 60       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 61       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 62       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 68       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 69       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `clock` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK027
$ nasm -f elf64 clock.asm
$ gcc clock.o -o clock
$ gdb -q ./clock
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 27 clock
```

#### Step 1 of 22, line 45: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 22, line 46: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 22, line 47: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main.main_Seconds>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 22, line 49: `mov eax, SECONDS`

*load the time*

```text
(gdb) x/i $rip
=> 0x555555555147 <main.main_Seconds>:    mov    eax,0x1cd8
(gdb) stepi
(gdb) info registers
* rax 0x1cd8             7384                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514c     <main.main_Seconds+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It puts the number 7384 (in hex `0x1cd8`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1cd8`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b8 d8 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 22, line 50: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Seconds+5>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1cd8             7384                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514e     <main.main_Seconds+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffeb08` (with a sign that is -5368).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x0`. `rip` was `0x55555555514c` and is now `0x55555555514e`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 22, line 51: `mov ecx, SIXTY`

*load 60*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Seconds+7>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0x1cd8             7384                   r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Seconds+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3c`. `rip` was `0x55555555514e` and is now `0x555555555153`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 22, line 52: `div ecx`

*divide, eax is minutes*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Seconds+12>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x7b               123                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555155     <main.main_Seconds+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 7384. It is divided by `ecx`, which is 60. Division gives two results: 7384 : 60 = 123, remainder 4. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1cd8` and is now `0x7b`. `rdx` was `0x0` and is now `0x4`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 22, line 53: `mov ebx, edx`

*keep the seconds left over*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Seconds+14>:    mov    ebx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7b               123                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Minutes>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ebx`. The number is `4`. Before, `ebx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x4`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`89 d3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 22, line 55: `xor edx, edx`

*clear the upper half again*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Minutes>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7b               123                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555159     <main.main_Minutes+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `4`.
- **Registers:**  `rdx` was `0x4` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 22, line 56: `div ecx`

*divide, eax is hours*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Minutes+2>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Minutes+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 123. It is divided by `ecx`, which is 60. Division gives two results: 123 : 60 = 2, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x7b` and is now `0x2`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x555555555159` and is now `0x55555555515b`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 22, line 57: `mov r12d, edx`

*keep the minutes left over*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Minutes+4>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `3`. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x3`. `rip` was `0x55555555515b` and is now `0x55555555515e`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 22, line 59: `mov esi, eax`

*load the hours*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Show>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x3                3                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Show+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `2`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x2`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 22, line 60: `mov edx, r12d`

*load the minutes*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Show+2>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Show+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `3`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 22, line 61: `mov ecx, ebx`

*load the seconds*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Show+5>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
* rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `4`. Before, `ecx` held 60 (in hex `0x3c`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x3c` and is now `0x4`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 22, line 62: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Show+7>:    lea    rdi,[rip+0x2ea4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Show+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 3d a4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 22, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x3                3                      r12 0x3                3                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Show+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `2`.
- **Registers:**  `rax` was `0x2` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 22, line 64: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Show+16>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555173
(gdb) continue
(gdb) info registers
* rax 0x8                8                    * r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x8                8                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x8`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x3` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x8`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 22, line 66: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555175     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x8                8                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 22, line 67: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555179     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x8                8                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555175` and is now `0x555555555179`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 22, line 68: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x8                8                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x3` and is now `0x7fffffffeaf8`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 22, line 69: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555517c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x8                8                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x4` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555517b` and is now `0x55555555517c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 22, line 70: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x8                8                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x1b6b13a46ff6fa2a
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x555555558018:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555517c` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 23 to 24 of the 24 steps of `wide`.** You find all of them in the extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf).

---

## More Programs

The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) shows the steps of the other programs of this chapter, too: `broken` (7), `change` (12), `crash` (4), `digits` (11), `fixed` (9), `gaps` (5), `order` (6), `seconds` (4), `tile` (11), `trace` (10).

[Back to Week 27](WEEK027.md)
