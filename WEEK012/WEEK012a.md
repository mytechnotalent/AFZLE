# Week 12a: Every Line and Every Step in GDB

This is the second notebook of [Week 12](WEEK012.md), *Speed: Caches, Pipelines and Why Memory Is Slow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `speed.asm`: the source code

```nasm
;
; FILE: speed.asm
;
; DESCRIPTION:
; Measures how long the processor waits for near and far memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern memset                                                   ; fills memory with one byte
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

ROOM                          equ 0x10000000                    ; 256 million bytes
NEAR_MASK                     equ 0x3FFF                        ; stay inside 16,384 bytes
FAR_MASK                      equ ROOM-1                        ; use all of it
NEAR_STEP                     equ 64                            ; way to the next place
FAR_STEP                      equ 262336                        ; way to a place that is far away
READS                         equ 4000000                       ; number of reads

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%s memory: %d ticks for each read", 10, 0          ; line for one result
Word_Near:
  db        "near", 0                                           ; name of the first test
Word_Far:
  db        "far ", 0                                           ; name of the second test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the time of many reads.
;
; @details Each address needs the number of the last read, so the processor has to wait for it.
;
; @param   rbx  address of the memory
; @param   r12d  way to the next place
; @param   r13d  mask that keeps the place inside
; @retval  eax  ticks for each read
;
Measure:
.Measure_Start:
  rdtsc                                                         ; read the clock into edx and eax
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  mov       r8, rax                                             ; keep the start
  xor       r9d, r9d                                            ; begin at place 0
  mov       ecx, READS                                          ; load the number of reads
.Measure_Next:
  mov       eax, [rbx+r9]                                       ; read four bytes, they are 0
  add       r9d, eax                                            ; use the number
  add       r9d, r12d                                           ; go to the next place
  and       r9d, r13d                                           ; stay inside
  dec       ecx                                                 ; count down
  jnz       .Measure_Next                                       ; repeat for all reads
.Measure_Stop:
  rdtsc                                                         ; read the clock again
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  sub       rax, r8                                             ; calculate the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, READS                                          ; load the number of reads
  div       rcx                                                 ; calculate the time of one read
  ret                                                           ; return to caller

;
; @brief   Tests near and far memory.
;
; @details The memory is written once, so that Linux really gives it to us.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       edi, ROOM                                           ; load the number of bytes
  call      malloc wrt ..plt                                    ; get them
  mov       rbx, rax                                            ; keep the address
  mov       rdi, rax                                            ; load the address
  xor       esi, esi                                            ; load 0
  mov       edx, ROOM                                           ; load the number of bytes
  call      memset wrt ..plt                                    ; write 0 everywhere
.main_Near:
  mov       r12d, NEAR_STEP                                     ; load the short way
  mov       r13d, NEAR_MASK                                     ; load the small room
  call      Measure                                             ; measure it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Word_Near]                                    ; load address of the name
  mov       edx, eax                                            ; load the ticks
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
.main_Far:
  mov       r12d, FAR_STEP                                      ; load the long way
  mov       r13d, FAR_MASK                                      ; load the large room
  call      Measure                                             ; measure it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Word_Far]                                     ; load address of the name
  mov       edx, eax                                            ; load the ticks
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show them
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
| 14       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 15       | `extern memset`                                           | `memset` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `ROOM equ 0x10000000`                                     | It gives a number a name: `ROOM` means `0x10000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `NEAR_MASK equ 0x3FFF`                                    | It gives a number a name: `NEAR_MASK` means `0x3FFF` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `FAR_MASK equ ROOM-1`                                     | It gives a number a name: `FAR_MASK` means `ROOM-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `NEAR_STEP equ 64`                                        | It gives a number a name: `NEAR_STEP` means `64` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `FAR_STEP equ 262336`                                     | It gives a number a name: `FAR_STEP` means `262336` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `READS equ 4000000`                                       | It gives a number a name: `READS` means `4000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "%s memory: %d ticks for each read", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Word_Near:`                                              | A name for the memory that follows. In the code, `Word_Near` is the address of its first byte, and `[Word_Near]` is what lies there. |
| 35       | `db "near", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Word_Far:`                                               | A name for the memory that follows. In the code, `Word_Far` is the address of its first byte, and `[Word_Far]` is what lies there. |
| 37       | `db "far ", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `Measure:`                                                | The function `Measure` begins here. What it does: Measures the time of many reads. |
| 56       | `.Measure_Start:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Start`. |
| 57       | `rdtsc`                                                   | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 58       | `shl rdx, 32`                                             | It moves all bits of `rdx` 32 places to the left. Zeros come in at the right. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 59       | `or rax, rdx`                                             | It sets every bit of `rax` to 1 where the number in `rdx` has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 60       | `mov r8, rax`                                             | It copies the number in `rax` into `r8`. `rax` keeps its number, the old number in `r8` is gone. No flag changes. |
| 61       | `xor r9d, r9d`                                            | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 62       | `mov ecx, READS`                                          | It puts the number `READS` (that is 4000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 63       | `.Measure_Next:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Next`. |
| 64       | `mov eax, [rbx+r9]`                                       | It goes to the memory at the address in `rbx` plus `r9`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 65       | `add r9d, eax`                                            | It adds the number in `eax` to `r9d` (4 bytes). The sum stays in `r9d`. Writing to `r9d` sets the upper half of `r9` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 66       | `add r9d, r12d`                                           | It adds the number in `r12d` to `r9d` (4 bytes). The sum stays in `r9d`. Writing to `r9d` sets the upper half of `r9` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `and r9d, r13d`                                           | It keeps the bits of `r9d` where the number in `r13d` also has a 1, and sets all others to 0. Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 68       | `dec ecx`                                                 | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 69       | `jnz .Measure_Next`                                       | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Measure_Next`. If no, it simply goes on with the next line. |
| 70       | `.Measure_Stop:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Stop`. |
| 71       | `rdtsc`                                                   | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 72       | `shl rdx, 32`                                             | It moves all bits of `rdx` 32 places to the left. Zeros come in at the right. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 73       | `or rax, rdx`                                             | It sets every bit of `rax` to 1 where the number in `rdx` has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 74       | `sub rax, r8`                                             | It subtracts the number in `r8` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 75       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 76       | `mov ecx, READS`                                          | It puts the number `READS` (that is 4000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 77       | `div rcx`                                                 | It divides the number in `rdx` and `rax` together by the number in `rcx`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 78       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `main:`                                                   | The function `main` begins here. What it does: Tests near and far memory. |
| 89       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 90       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 91       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 92       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `mov edi, ROOM`                                           | It puts the number `ROOM` (that is 0x10000000) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 94       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gets memory from the heap. The words `wrt ..plt` let the linker find it in a library. |
| 95       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 96       | `mov rdi, rax`                                            | It copies the number in `rax` into `rdi`. `rax` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 97       | `xor esi, esi`                                            | It compares `esi` with itself, bit by bit. Equal bits give 0, so `esi` becomes 0. This is the short way to write 0 into a register. Writing to `esi` sets the upper half of `rsi` to 0. ZF becomes 1. |
| 98       | `mov edx, ROOM`                                           | It puts the number `ROOM` (that is 0x10000000) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 99       | `call memset wrt ..plt`                                   | It calls the function `memset`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memset`. When `memset` is done, its `ret` comes back to the next line. What `memset` does: fills memory with one byte. The words `wrt ..plt` let the linker find it in a library. |
| 100      | `.main_Near:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Near`. |
| 101      | `mov r12d, NEAR_STEP`                                     | It puts the number `NEAR_STEP` (that is 64) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 102      | `mov r13d, NEAR_MASK`                                     | It puts the number `NEAR_MASK` (that is 0x3FFF) into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 103      | `call Measure`                                            | It calls the function `Measure`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Measure`. When `Measure` is done, its `ret` comes back to the next line. What `Measure` does: Measures the time of many reads. |
| 104      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 105      | `lea rsi, [Word_Near]`                                    | It works out the address of `Word_Near` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 106      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 107      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 108      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 109      | `.main_Far:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Far`. |
| 110      | `mov r12d, FAR_STEP`                                      | It puts the number `FAR_STEP` (that is 262336) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 111      | `mov r13d, FAR_MASK`                                      | It puts the number `FAR_MASK` (that is ROOM-1) into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 112      | `call Measure`                                            | It calls the function `Measure`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Measure`. When `Measure` is done, its `ret` comes back to the next line. What `Measure` does: Measures the time of many reads. |
| 113      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `lea rsi, [Word_Far]`                                     | It works out the address of `Word_Far` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 116      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 117      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 118      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 119      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 120      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 121      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 122      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 123      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 129      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `speed` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK012
$ nasm -f elf64 speed.asm
$ gcc speed.o -o speed
$ gdb -q ./speed
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555519c in main ()
(gdb) x/i $rip
=> 0x55555555519c <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 12 speed
```

#### Step 1 of 63, line 90: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555519c <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x55555555519d     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe888` becomes `0x7fffffffe880`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x55555555519c` and is now `0x55555555519d`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe880`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 63, line 91: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x55555555519f     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x000055555555519c    0x00007fffffffe8f0
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe880` becomes `0x7fffffffe878`. Then the number `0x7fffffffe9b8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x55555555519d` and is now `0x55555555519f`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `b8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9b8`.

#### Step 3 of 63, line 92: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555519f <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551a1     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe878` becomes `0x7fffffffe870`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe870`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 63, line 93: `mov edi, ROOM`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main+5>:    mov    edi,0x10000000
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
* rdi 0x10000000         268435456              r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551a6     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435456 (in hex `0x10000000`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x10000000`. `rip` was `0x5555555551a1` and is now `0x5555555551a6`. The instruction is 5 bytes long (`bf 00 00 00 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 63, line 94: `call malloc wrt ..plt`

*get them*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main+10>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7fffe7bff010     140737081503760      * r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x0                0                    * r10 0x10001000         268439552              ss     0x2b               43
* rcx 0x7ffff7e12180     140737352114560      * r11 0x246              582                    ds     0x0                0
* rdx 0x10000ff2         268439538              r12 0x7fffffffe9b8     140737488349624        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffe7bff010     140737081503760        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ab     <main+15>           gs_base 0x0                0
* r8  0x7ffff7ddc987     140737351895431      * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7fffe7bff010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7fffe7bff010`. `rcx` was `0x555555557db0` and is now `0x7ffff7e12180`. `rdx` was `0x7fffffffe9c8` and is now `0x10000ff2`. `rsi` was `0x7fffffffe9b8` and is now `0x0`. `rdi` was `0x10000000` and is now `0x7fffe7bff010`. `r8` was `0x7ffff7e12680` and is now `0x7ffff7ddc987`. `r9` was `0x7ffff7e13fa0` and is now `0x7fffffffe774`. `r10` was `0x0` and is now `0x10001000`. `r11` was `0x203` and is now `0x246`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 63, line 95: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main+15>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
* rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x10000ff2         268439538              r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffe7bff010     140737081503760        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ae     <main+18>           gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x7fffe7bff010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7fffe7bff010`. `rip` was `0x5555555551ab` and is now `0x5555555551ae`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 63, line 96: `mov rdi, rax`

*load the address*

```text
(gdb) x/i $rip
=> 0x5555555551ae <main+18>:    mov    rdi,rax
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x10000ff2         268439538              r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffe7bff010     140737081503760        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b1     <main+21>           gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rdi`. The number is `0x7fffe7bff010`. The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551ae` and is now `0x5555555551b1`. The instruction is 3 bytes long (`48 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 63, line 97: `xor esi, esi`

*load 0*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+21>:    xor    esi,esi
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x10000ff2         268439538              r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffe7bff010     140737081503760        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b3     <main+23>           gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `esi`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551b1` and is now `0x5555555551b3`. The instruction is 2 bytes long (`31 f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 63, line 98: `mov edx, ROOM`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x5555555551b3 <main+23>:    mov    edx,0x10000000
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
* rdx 0x10000000         268435456              r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffe7bff010     140737081503760        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551b8     <main+28>           gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435456 (in hex `0x10000000`) into `edx`. That fills 4 bytes. Before, `edx` held `0x10000ff2`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000ff2` and is now `0x10000000`. `rip` was `0x5555555551b3` and is now `0x5555555551b8`. The instruction is 5 bytes long (`ba 00 00 00 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 63, line 99: `call memset wrt ..plt`

*write 0 everywhere*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main+28>:    call   0x555555555040 <memset@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551bd
(gdb) continue
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
* rdx 0x7ffff7bfef90     140737349939088        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551bd     <main.main_Near>    gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `memset wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7fffe7bff010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x10000000` and is now `0x7ffff7bfef90`. `rdi` was `0x7fffe7bff010` and is now `0x7ffff7bfefa0`. `rip` was `0x5555555551b8` and is now `0x5555555551bd`. The instruction is 5 bytes long (`e8 83 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 63, line 101: `mov r12d, NEAR_STEP`

*load the short way*

```text
(gdb) x/i $rip
=> 0x5555555551bd <main.main_Near>:    mov    r12d,0x40
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bfef90     140737349939088      * r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c3     <main.main_Near+6>   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 64 (in hex `0x40`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe9b8` (with a sign that is -5704). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9b8` and is now `0x40`. `rip` was `0x5555555551bd` and is now `0x5555555551c3`. The instruction is 6 bytes long (`41 bc 40 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 63, line 102: `mov r13d, NEAR_MASK`

*load the small room*

```text
(gdb) x/i $rip
=> 0x5555555551c3 <main.main_Near+6>:    mov    r13d,0x3fff
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bfef90     140737349939088        r12 0x40               64                     es     0x0                0
  rsi 0x0                0                    * r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551c9     <main.main_Near+12>   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 16383 (in hex `0x3fff`) into `r13d`. That fills 4 bytes. Before, `r13d` held `1`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x3fff`. `rip` was `0x5555555551c3` and is now `0x5555555551c9`. The instruction is 6 bytes long (`41 bd ff 3f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 63, line 103: `call Measure`

*measure it*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main.main_Near+12>:    call   0x555555555160 <Measure.Measure_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7fffe7bff010     140737081503760        r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x7ffff7bfef90     140737349939088        r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555160     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ce`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Measure`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551c9` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `ce 51 55 55 55 55 00 00`. As a number that is `0x5555555551ce`.

#### Step 14 of 63, line 57: `rdtsc`

*read the clock into edx and eax*

```text
(gdb) x/i $rip
=> 0x555555555160 <Measure.Measure_Start>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0xdada90a6         3671756966             r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
* rdx 0x2557             9559                   r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555162     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0x7fffe7bff010` and is now `0xdada90a6`. `rdx` was `0x7ffff7bfef90` and is now `0x2557`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 63, line 58: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x555555555162 <Measure.Measure_Start+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0xdada90a6         3671756966             r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
* rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555166     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0010 0101 0101 0111 before = 95590000 0000 0000 0000 0010 0101 0101 0111 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x255700000000`
- **Registers:**  `rdx` was `0x2557` and is now `0x255700000000`. `rip` was `0x555555555162` and is now `0x555555555166`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 63, line 59: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x555555555166 <Measure.Measure_Start+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x2557dada90a6     41059264139430         r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555169     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x7ffff7ddc987     140737351895431        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 1101 1010 1101 1010 1001 0000 1010 0110 first0000 0000 0000 0000 0010 0101 0101 0111 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0010 0101 0101 0111 1101 1010 1101 1010 1001 0000 1010 0110 result = 0x2557dada90a6`
- **Registers:**  `rax` was `0xdada90a6` and is now `0x2557dada90a6`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 63, line 60: `mov r8, rax`

*keep the start*

```text
(gdb) x/i $rip
=> 0x555555555169 <Measure.Measure_Start+9>:    mov    r8,rax
(gdb) stepi
(gdb) info registers
  rax 0x2557dada90a6     41059264139430         r9  0x7fffffffe774     140737488349044        cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555516c     <Measure.Measure_St…   gs_base 0x0                0
* r8  0x2557dada90a6     41059264139430         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r8`. The number is `0x2557dada90a6`. Before, `r8` held `0x7ffff7ddc987`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffff7ddc987` and is now `0x2557dada90a6`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`49 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 63, line 61: `xor r9d, r9d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x55555555516c <Measure.Measure_Start+12>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x2557dada90a6     41059264139430       * r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x7ffff7e12180     140737352114560        r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555516f     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held `0xffffe774` (with a sign that is -6284).
- **Registers:**  `r9` was `0x7fffffffe774` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 63, line 62: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x55555555516f <Measure.Measure_Start+15>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0x2557dada90a6     41059264139430         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
* rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555174     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xf7e12180`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ffff7e12180` and is now `0x3d0900`. `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 63, line 64: `mov eax, [rbx+r9]`

*read four bytes, they are 0*

```text
(gdb) x/i $rip
=> 0x555555555174 <Measure.Measure_Next>:    mov    eax,DWORD PTR [rbx+r9*1]
(gdb) x/4xb 0x7fffe7bff010
0x7fffe7bff010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555178     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/4xb 0x7fffe7bff010
0x7fffe7bff010:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffe7bff010` and `r9` holds `0`. It calculates `rbx+r9` and gets `0x7fffe7bff010`. It copies 4 bytes from the memory at `[rbx+r9]` into `eax`. The number is `0`. Before, `eax` held `0xdada90a6`. That old number is gone now. The memory at `[rbx+r9]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x2557dada90a6` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`42 8b 04 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffe7bff010`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 21 of 63, line 65: `add r9d, eax`

*use the number*

```text
(gdb) x/i $rip
=> 0x555555555178 <Measure.Measure_Next+4>:    add    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517b     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held `0`. `eax` holds `0`. The processor calculates 0 + 0 = 0 and puts the result into `r9d`.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`41 01 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 63, line 66: `add r9d, r12d`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x55555555517b <Measure.Measure_Next+7>:    add    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517e     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held `0`. `r12d` holds 64 (in hex `0x40`). The processor calculates 0 + 64 = 64 and puts the result into `r9d`.
- **Registers:**  `r9` was `0x0` and is now `0x40`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`45 01 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 63, line 67: `and r9d, r13d`

*stay inside*

```text
(gdb) x/i $rip
=> 0x55555555517e <Measure.Measure_Next+10>:    and    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555181     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 0000 first0000 0000 0000 0000 0011 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`45 21 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 63, line 68: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x555555555181 <Measure.Measure_Next+13>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
* rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555183     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `ecx` held 4000000 (in hex `0x3d0900`). `dec` subtracts 1, and now it holds 3999999 (in hex `0x3d08ff`).
- **Registers:**  `rcx` was `0x3d0900` and is now `0x3d08ff`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 63, line 69: `jnz .Measure_Next`

*repeat for all reads*

```text
(gdb) x/i $rip
=> 0x555555555183 <Measure.Measure_Next+15>:    jne    0x555555555174 <Measure.Measure_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555174     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Measure_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555183` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 63, line 64: `mov eax, [rbx+r9]`

*read four bytes, they are 0*

```text
(gdb) x/i $rip
=> 0x555555555174 <Measure.Measure_Next>:    mov    eax,DWORD PTR [rbx+r9*1]
(gdb) x/4xb 0x7fffe7bff050
0x7fffe7bff050:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555178     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/4xb 0x7fffe7bff050
0x7fffe7bff050:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffe7bff010` and `r9` holds 64 (in hex `0x40`). It calculates `rbx+r9` and gets `0x7fffe7bff050`. It copies 4 bytes from the memory at `[rbx+r9]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+r9]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`42 8b 04 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffe7bff050`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 63, line 65: `add r9d, eax`

*use the number*

```text
(gdb) x/i $rip
=> 0x555555555178 <Measure.Measure_Next+4>:    add    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x40               64                     cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517b     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held 64 (in hex `0x40`). `eax` holds `0`. The processor calculates 64 + 0 = 64 and puts the result into `r9d`.
- **Registers:**  `rip` was `0x555555555178` and is now `0x55555555517b`. The instruction is 3 bytes long (`41 01 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 63, line 66: `add r9d, r12d`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x55555555517b <Measure.Measure_Next+7>:    add    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r9  0x80               128                    cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555517e     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held 64 (in hex `0x40`). `r12d` holds 64 (in hex `0x40`). The processor calculates 64 + 64 = 128 and puts the result into `r9d`.
- **Registers:**  `r9` was `0x40` and is now `0x80`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`45 01 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 63, line 67: `and r9d, r13d`

*stay inside*

```text
(gdb) x/i $rip
=> 0x55555555517e <Measure.Measure_Next+10>:    and    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x80               128                    cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08ff           3999999                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555181     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 1000 0000 first0000 0000 0000 0000 0011 1111 1111 1111 second0000 0000 0000 0000 0000 0000 1000 0000 result = 128`
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`45 21 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 63, line 68: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x555555555181 <Measure.Measure_Next+13>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x80               128                    cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
* rcx 0x3d08fe           3999998                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555183     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `ecx` held 3999999 (in hex `0x3d08ff`). `dec` subtracts 1, and now it holds 3999998 (in hex `0x3d08fe`).
- **Registers:**  `rcx` was `0x3d08ff` and is now `0x3d08fe`. `rip` was `0x555555555181` and is now `0x555555555183`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 63, line 69: `jnz .Measure_Next`

*repeat for all reads*

```text
(gdb) x/i $rip
=> 0x555555555183 <Measure.Measure_Next+15>:    jne    0x555555555174 <Measure.Measure_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x80               128                    cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d08fe           3999998                r11 0x246              582                    ds     0x0                0
  rdx 0x255700000000     41055592382464         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555174     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Measure_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555183` and is now `0x555555555174`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-23
(gdb) continue
```

#### Step 32 of 63, line 71: `rdtsc`

*read the clock again*

```text
(gdb) x/i $rip
=> 0x555555555185 <Measure.Measure_Stop>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0xa0ff14bd         2701071549             r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
* rdx 0x2566             9574                   r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555187     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0x0` and is now `0xa0ff14bd`. `rdx` was `0x255700000000` and is now `0x2566`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 63, line 72: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x555555555187 <Measure.Measure_Stop+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa0ff14bd         2701071549             r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
* rdx 0x256600000000     41120016891904         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555518b     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0010 0101 0110 0110 before = 95740000 0000 0000 0000 0010 0101 0110 0110 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x256600000000`
- **Registers:**  `rdx` was `0x2566` and is now `0x256600000000`. `rip` was `0x555555555187` and is now `0x55555555518b`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 63, line 73: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x55555555518b <Measure.Measure_Stop+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x2566a0ff14bd     41122717963453         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555518e     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 1010 0000 1111 1111 0001 0100 1011 1101 first0000 0000 0000 0000 0010 0101 0110 0110 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0010 0101 0110 0110 1010 0000 1111 1111 0001 0100 1011 1101 result = 0x2566a0ff14bd`
- **Registers:**  `rax` was `0xa0ff14bd` and is now `0x2566a0ff14bd`. `rip` was `0x55555555518b` and is now `0x55555555518e`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 63, line 74: `sub rax, r8`

*calculate the time*

```text
(gdb) x/i $rip
=> 0x55555555518e <Measure.Measure_Stop+9>:    sub    rax,r8
(gdb) stepi
(gdb) info registers
* rax 0xec6248417        63453824023            r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555191     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `rax` held `0x2566a0ff14bd`. `r8` holds `0x2557dada90a6`. The processor calculates 0x2566a0ff14bd − 0x2557dada90a6 = 0xec6248417 and puts the result into `rax`.
- **Registers:**  `rax` was `0x2566a0ff14bd` and is now `0xec6248417`. `rip` was `0x55555555518e` and is now `0x555555555191`. The instruction is 3 bytes long (`4c 29 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 63, line 75: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x555555555191 <Measure.Measure_Stop+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xec6248417        63453824023            r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x0                0                      r11 0x246              582                    ds     0x0                0
* rdx 0x0                0                      r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555193     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rdx` was `0x256600000000` and is now `0x0`. `rip` was `0x555555555191` and is now `0x555555555193`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 63, line 76: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x555555555193 <Measure.Measure_Stop+14>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0xec6248417        63453824023            r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
* rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x0                0                      r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555198     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3d0900`. `rip` was `0x555555555193` and is now `0x555555555198`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 63, line 77: `div rcx`

*calculate the time of one read*

```text
(gdb) x/i $rip
=> 0x555555555198 <Measure.Measure_Stop+19>:    div    rcx
(gdb) stepi
(gdb) info registers
* rax 0x3df7             15863                  r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
* rdx 0x1bd517           1824023                r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555519b     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551ce    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 63453824023. It is divided by `rcx`, which is 4000000. Division gives two results: 63453824023 : 4000000 = 15863, remainder 1824023. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rax` was `0xec6248417` and is now `0x3df7`. `rdx` was `0x0` and is now `0x1bd517`. `rip` was `0x555555555198` and is now `0x55555555519b`. The instruction is 3 bytes long (`48 f7 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 63, line 78: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555519b <Measure.Measure_Stop+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3df7             15863                  r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x1bd517           1824023                r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7ffff7bfefa0     140737349939104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551ce     <main.main_Near+17>   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ce`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x55555555519b` and is now `0x5555555551ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `ce 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 63, line 104: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Near+17>:    lea    rdi,[rip+0x2e3b]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3df7             15863                  r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x1bd517           1824023                r12 0x40               64                     es     0x0                0
  rsi 0x0                0                      r13 0x3fff             16383                  fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551d5     <main.main_Near+24>   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7ffff7bfefa0` and is now `0x555555558010`. `rip` was `0x5555555551ce` and is now `0x5555555551d5`. The instruction is 7 bytes long (`48 8d 3d 3b 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 63, line 105: `lea rsi, [Word_Near]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <main.main_Near+24>:    lea    rsi,[rip+0x2e57]        # 0x555555558033
(gdb) stepi
(gdb) info registers
  rax 0x3df7             15863                  r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x1bd517           1824023                r12 0x40               64                     es     0x0                0
* rsi 0x555555558033     93824992247859         r13 0x3fff             16383                  fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551dc     <main.main_Near+31>   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558033` goes into `rsi`. This is the address of `Word_Near`.
- **Registers:**  `rsi` was `0x0` and is now `0x555555558033`. `rip` was `0x5555555551d5` and is now `0x5555555551dc`. The instruction is 7 bytes long (`48 8d 35 57 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 63, line 106: `mov edx, eax`

*load the ticks*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Near+31>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x3df7             15863                  r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
* rdx 0x3df7             15863                  r12 0x40               64                     es     0x0                0
  rsi 0x555555558033     93824992247859         r13 0x3fff             16383                  fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551de     <main.main_Near+33>   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 15863 (in hex `0x3df7`). Before, `edx` held `0x1bd517`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1bd517` and is now `0x3df7`. `rip` was `0x5555555551dc` and is now `0x5555555551de`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 63, line 107: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551de <main.main_Near+33>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x10001000         268439552              ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x246              582                    ds     0x0                0
  rdx 0x3df7             15863                  r12 0x40               64                     es     0x0                0
  rsi 0x555555558033     93824992247859         r13 0x3fff             16383                  fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e0     <main.main_Near+35>   gs_base 0x0                0
  r8  0x2557dada90a6     41059264139430         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15863 (in hex `0x3df7`).
- **Registers:**  `rax` was `0x3df7` and is now `0x0`. `rip` was `0x5555555551de` and is now `0x5555555551e0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 63, line 108: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Near+35>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x5555555551e5
(gdb) continue
(gdb) info registers
* rax 0x27               39                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760      * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x40               64                     es     0x0                0
* rsi 0x7fffffffe6c0     140737488348864        r13 0x3fff             16383                  fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551e5     <main.main_Far>     gs_base 0x0                0
* r8  0x27               39                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 39 (in hex `0x27`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x27`. `rcx` was `0x3d0900` and is now `0x0`. `rdx` was `0x3df7` and is now `0x0`. `rsi` was `0x555555558033` and is now `0x7fffffffe6c0`. `rdi` was `0x555555558010` and is now `0x7fffffffe690`. `r8` was `0x2557dada90a6` and is now `0x27`. `r10` was `0x10001000` and is now `0x1010`. `r11` was `0x246` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551e0` and is now `0x5555555551e5`. The instruction is 5 bytes long (`e8 4b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 63, line 110: `mov r12d, FAR_STEP`

*load the long way*

```text
(gdb) x/i $rip
=> 0x5555555551e5 <main.main_Far>:    mov    r12d,0x400c0
(gdb) stepi
(gdb) info registers
  rax 0x27               39                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x3fff             16383                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551eb     <main.main_Far+6>   gs_base 0x0                0
  r8  0x27               39                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 262336 (in hex `0x400c0`) into `r12d`. That fills 4 bytes. Before, `r12d` held 64 (in hex `0x40`). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x40` and is now `0x400c0`. `rip` was `0x5555555551e5` and is now `0x5555555551eb`. The instruction is 6 bytes long (`41 bc c0 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 63, line 111: `mov r13d, FAR_MASK`

*load the large room*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Far+6>:    mov    r13d,0xfffffff
(gdb) stepi
(gdb) info registers
  rax 0x27               39                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864      * r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551f1     <main.main_Far+12>   gs_base 0x0                0
  r8  0x27               39                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435455 (in hex `0xfffffff`) into `r13d`. That fills 4 bytes. Before, `r13d` held 16383 (in hex `0x3fff`). That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x3fff` and is now `0xfffffff`. `rip` was `0x5555555551eb` and is now `0x5555555551f1`. The instruction is 6 bytes long (`41 bd ff ff ff 0f`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 63, line 112: `call Measure`

*measure it*

```text
(gdb) x/i $rip
=> 0x5555555551f1 <main.main_Far+12>:    call   0x555555555160 <Measure.Measure_Start>
(gdb) stepi
(gdb) info registers
  rax 0x27               39                     r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555160     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x27               39                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551f6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Measure`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x5555555551f1` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `f6 51 55 55 55 55 00 00`. As a number that is `0x5555555551f6`.

#### Step 48 of 63, line 57: `rdtsc`

*read the clock into edx and eax*

```text
(gdb) x/i $rip
=> 0x555555555160 <Measure.Measure_Start>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0xdb4086fd         3678439165             r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2566             9574                   r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555162     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x27               39                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0x27` and is now `0xdb4086fd`. `rdx` was `0x0` and is now `0x2566`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 63, line 58: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x555555555162 <Measure.Measure_Start+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0xdb4086fd         3678439165             r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x256600000000     41120016891904         r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555166     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x27               39                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0010 0101 0110 0110 before = 95740000 0000 0000 0000 0010 0101 0110 0110 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x256600000000`
- **Registers:**  `rdx` was `0x2566` and is now `0x256600000000`. `rip` was `0x555555555162` and is now `0x555555555166`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 63, line 59: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x555555555166 <Measure.Measure_Start+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x2566db4086fd     41123695331069         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555169     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x27               39                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 1101 1011 0100 0000 1000 0110 1111 1101 first0000 0000 0000 0000 0010 0101 0110 0110 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0010 0101 0110 0110 1101 1011 0100 0000 1000 0110 1111 1101 result = 0x2566db4086fd`
- **Registers:**  `rax` was `0xdb4086fd` and is now `0x2566db4086fd`. `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 63, line 60: `mov r8, rax`

*keep the start*

```text
(gdb) x/i $rip
=> 0x555555555169 <Measure.Measure_Start+9>:    mov    r8,rax
(gdb) stepi
(gdb) info registers
  rax 0x2566db4086fd     41123695331069         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555516c     <Measure.Measure_St…   gs_base 0x0                0
* r8  0x2566db4086fd     41123695331069         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r8`. The number is `0x2566db4086fd`. Before, `r8` held 39 (in hex `0x27`). That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x27` and is now `0x2566db4086fd`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`49 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 63, line 61: `xor r9d, r9d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x55555555516c <Measure.Measure_Start+12>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x2566db4086fd     41123695331069         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x55555555516f     <Measure.Measure_St…   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held `0`.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 63, line 62: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x55555555516f <Measure.Measure_Start+15>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0x2566db4086fd     41123695331069         r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
* rcx 0x3d0900           4000000                r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x256600000000     41120016891904         r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555555174     <Measure.Measure_Ne…   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00005555555551f6    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3d0900`. `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+90
(gdb) continue
```

#### Step 54 of 63, line 113: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551f6 <main.main_Far+17>:    lea    rdi,[rip+0x2e13]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x8a1              2209                   r9  0x1c6c000          29802496               cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x31c9b1           3262897                r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0xfffffff          268435455              fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x5555555551fd     <main.main_Far+24>   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x555555558010`. `rip` was `0x5555555551f6` and is now `0x5555555551fd`. The instruction is 7 bytes long (`48 8d 3d 13 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 63, line 114: `lea rsi, [Word_Far]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551fd <main.main_Far+24>:    lea    rsi,[rip+0x2e34]        # 0x555555558038
(gdb) stepi
(gdb) info registers
  rax 0x8a1              2209                   r9  0x1c6c000          29802496               cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x31c9b1           3262897                r12 0x400c0            262336                 es     0x0                0
* rsi 0x555555558038     93824992247864         r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555204     <main.main_Far+31>   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558038` goes into `rsi`. This is the address of `Word_Far`.
- **Registers:**  `rsi` was `0x7fffffffe6c0` and is now `0x555555558038`. `rip` was `0x5555555551fd` and is now `0x555555555204`. The instruction is 7 bytes long (`48 8d 35 34 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 63, line 115: `mov edx, eax`

*load the ticks*

```text
(gdb) x/i $rip
=> 0x555555555204 <main.main_Far+31>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x8a1              2209                   r9  0x1c6c000          29802496               cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x8a1              2209                   r12 0x400c0            262336                 es     0x0                0
  rsi 0x555555558038     93824992247864         r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555206     <main.main_Far+33>   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 2209 (in hex `0x8a1`). Before, `edx` held `0x31c9b1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x31c9b1` and is now `0x8a1`. `rip` was `0x555555555204` and is now `0x555555555206`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 63, line 116: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555206 <main.main_Far+33>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1c6c000          29802496               cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1010             4112                   ss     0x2b               43
  rcx 0x3d0900           4000000                r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x8a1              2209                   r12 0x400c0            262336                 es     0x0                0
  rsi 0x555555558038     93824992247864         r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555555208     <main.main_Far+35>   gs_base 0x0                0
  r8  0x2566db4086fd     41123695331069         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 2209 (in hex `0x8a1`).
- **Registers:**  `rax` was `0x8a1` and is now `0x0`. `rip` was `0x555555555206` and is now `0x555555555208`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 63, line 117: `call printf wrt ..plt`

*show them*

```text
(gdb) x/i $rip
=> 0x555555555208 <main.main_Far+35>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x55555555520d
(gdb) continue
(gdb) info registers
* rax 0x26               38                   * r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760      * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x400c0            262336                 es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0xfffffff          268435455              fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555520d     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x3d0900` and is now `0x0`. `rdx` was `0x8a1` and is now `0x0`. `rsi` was `0x555555558038` and is now `0x7fffffffe6c1`. `rdi` was `0x555555558010` and is now `0x7fffffffe690`. `r8` was `0x2566db4086fd` and is now `0x0`. `r9` was `0x1c6c000` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555208` and is now `0x55555555520d`. The instruction is 5 bytes long (`e8 23 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 63, line 119: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555520d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xfffffff          268435455              fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x55555555520f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x55555555520d` and is now `0x55555555520f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 63, line 120: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555520f <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x400c0            262336                 es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555555211     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x000055555555519c    0x00007fffffffe8f0
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe870` becomes `0x7fffffffe878`.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `r13` was `0xfffffff` and is now `0x1`. `rip` was `0x55555555520f` and is now `0x555555555211`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe870`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 63, line 121: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555211 <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffe7bff010     140737081503760        r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555555213     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9b8`. Then `rsp` becomes 8 larger: `0x7fffffffe878` becomes `0x7fffffffe880`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `r12` was `0x400c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555211` and is now `0x555555555213`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `b8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 62 of 63, line 122: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555213 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555555214     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007ffff7c2a601    0x00007fffffffe970
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001f7fc0000
0x7fffffffe8a8:    0x000055555555519c    0x00007fffffffe8f0
0x7fffffffe8b8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe880` becomes `0x7fffffffe888`.
- **Registers:**  `rbx` was `0x7fffe7bff010` and is now `0x0`. `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x555555555213` and is now `0x555555555214`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe880`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 63, line 123: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555214 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x00007fffffffe970    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001f7fc0000    0x000055555555519c
0x7fffffffe8b0:    0x00007fffffffe8f0    0x00007ffff7fe2d46
0x7fffffffe8c0:    0x0000000000000000    0x5188935bf251b41a
(gdb) x/45xb 0x555555558010
0x555555558010:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x555555558018:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x555555558020:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x555555558028:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x555555558030:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x555555558038:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `rip` was `0x555555555214` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

[Back to Week 12](WEEK012.md)
