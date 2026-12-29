# Week 18a: Every Line and Every Step in GDB

This is the second notebook of [Week 18](WEEK018.md), *Encoding: How an Instruction Becomes Bytes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `byhand.asm`: the source code

```nasm
;
; FILE: byhand.asm
;
; DESCRIPTION:
; A program without a single mnemonic. The bytes were made by hand.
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
; @brief   Gives 42 to Linux.
;
; @details NASM only copies these bytes into the file. The processor does the rest.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  db        0xB8, 0x28, 0x00, 0x00, 0x00                        ; mov eax, 40
  db        0x83, 0xC0, 0x02                                    ; add eax, 2
  db        0xC3                                                ; ret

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
| 28       | `main:`                                                   | The function `main` begins here. What it does: Gives 42 to Linux. |
| 29       | `.main_Start:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `db 0xB8, 0x28, 0x00, 0x00, 0x00`                         | It writes 5 numbers into memory. `db` means 1 byte for each number. |
| 31       | `db 0x83, 0xC0, 0x02`                                     | It writes 3 numbers into memory. `db` means 1 byte for each number. |
| 32       | `db 0xC3`                                                 | It writes a number into memory. `db` means 1 byte for each number. |
| 38       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `byhand` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK018
$ nasm -f elf64 byhand.asm
$ gcc byhand.o -o byhand
$ gdb -q ./byhand
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x28
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 18 byhand
```

#### Step 1 of 3, line 30: `db 0xB8, 0x28, 0x00, 0x00, 0x00`

*mov eax, 40*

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
```

- **What:** It puts the number 40 (in hex `0x28`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x28`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 3, line 31: `db 0x83, 0xC0, 0x02`

*add eax, 2*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    add    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555138     <main+8>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `eax` held 40 (in hex `0x28`). The processor calculates 40 + 2 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x28` and is now `0x2a`. `rip` was `0x555555555135` and is now `0x555555555138`. The instruction is 3 bytes long (`83 c0 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 3, line 32: `db 0xC3`

*ret*

```text
(gdb) x/i $rip
=> 0x555555555138 <main+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x198edec53aac46c8
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555138` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `inside.asm`: the source code

```nasm
;
; FILE: inside.asm
;
; DESCRIPTION:
; A program that shows the bytes of its own instructions.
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
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Four instructions that never run.
;
; @details They are only here to be looked at.
;
; @param   None
; @retval  None
;
Sample:
.Sample_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       ecx, 5                                              ; put 5 into ecx
  add       eax, ecx                                            ; add ecx to eax
  ret                                                           ; return to caller
.Sample_End:

;
; @brief   Shows every byte of Sample.
;
; @details Code is only memory. So a program can read it like any other bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rbx, [Sample]                                       ; load address of the first byte
  lea       r12, [Sample.Sample_End]                            ; load address behind the last byte
.main_Next:
  lea       rdi, [Text_Byte]                                    ; load address of the text
  movzx     esi, byte [rbx]                                     ; load one byte of code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       rbx                                                 ; go to the next byte
  cmp       rbx, r12                                            ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
  lea       rdi, [Text_End]                                     ; load address of the new line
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
| 23       | `Text_Byte:`                                              | A name for the memory that follows. In the code, `Text_Byte` is the address of its first byte, and `[Text_Byte]` is what lies there. |
| 24       | `db "%02X ", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text_End:`                                               | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 26       | `db 10, 0`                                                | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `Sample:`                                                 | The function `Sample` begins here. What it does: Four instructions that never run. |
| 43       | `.Sample_Start:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sample_Start`. |
| 44       | `mov eax, 5`                                              | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 45       | `mov ecx, 5`                                              | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 46       | `add eax, ecx`                                            | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 47       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 48       | `.Sample_End:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sample_End`. |
| 58       | `main:`                                                   | The function `main` begins here. What it does: Shows every byte of Sample. |
| 59       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 60       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `lea rbx, [Sample]`                                       | It works out the address of `Sample` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea r12, [Sample.Sample_End]`                            | It works out the address the distance of the field `Sample.Sample_End` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 66       | `lea rdi, [Text_Byte]`                                    | It works out the address of `Text_Byte` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `movzx esi, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `inc rbx`                                                 | It adds 1 to `rbx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 71       | `cmp rbx, r12`                                            | It compares the number in `rbx` (8 bytes) with the number in `r12`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 72       | `jne .main_Next`                                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 73       | `lea rdi, [Text_End]`                                     | It works out the address of `Text_End` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 76       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 87       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `inside` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK018
$ nasm -f elf64 inside.asm
$ gcc inside.o -o inside
$ gdb -q ./inside
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555514d in main ()
(gdb) x/i $rip
=> 0x55555555514d <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 18 inside
```

#### Step 1 of 104, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f0     0x7fffffffe8f0       * rip    0x55555555514e     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8f8` becomes `0x7fffffffe8f0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8f8` and is now `0x7fffffffe8f0`. `rip` was `0x55555555514d` and is now `0x55555555514e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8f0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 104, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514e <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e8     0x7fffffffe8e8       * rip    0x555555555150     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e8:    0x00007fffffffea28    0x0000000000000000
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x000055555555514d    0x00007fffffffe960
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe8f0` becomes `0x7fffffffe8e8`. Then the number `0x7fffffffea28` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe8f0` and is now `0x7fffffffe8e8`. `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe8e8`, holds `28 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffea28`.

#### Step 3 of 104, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555154     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8e8`. The processor calculates 0x7fffffffe8e8 − 8 = 0x7fffffffe8e0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe8e8` and is now `0x7fffffffe8e0`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 104, line 63: `lea rbx, [Sample]`

*load address of the first byte*

```text
(gdb) x/i $rip
=> 0x555555555154 <main+7>:    lea    rbx,[rip+0xffffffffffffffe5]        # 0x555555555140 <Sample.Sample_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555555140     93824992235840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555515b     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555140` goes into `rbx`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555555140`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 1d e5 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 104, line 64: `lea r12, [Sample.Sample_End]`

*load address behind the last byte*

```text
(gdb) x/i $rip
=> 0x55555555515b <main+14>:    lea    r12,[rip+0xffffffffffffffeb]        # 0x55555555514d <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555555140     93824992235840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752      * r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555514d` goes into `r12`.
- **Registers:**  `r12` was `0x7fffffffea28` and is now `0x55555555514d`. `rip` was `0x55555555515b` and is now `0x555555555162`. The instruction is 7 bytes long (`4c 8d 25 eb ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555555140     93824992235840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffea28     140737488349736        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555140
0x555555555140 <Sample.Sample_Start>:    0xb8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555555140     93824992235840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0xb8               184                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555140
0x555555555140 <Sample.Sample_Start>:    0xb8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555140`. That is the address: `0x555555555140`. It takes the small number `0xb8` (with a sign that is -72) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 184 (in hex `0xb8`).
- **Registers:**  `rsi` was `0x7fffffffea28` and is now `0xb8`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555140`: `b8`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555555140     93824992235840         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffea38     140737488349752        r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0xb8               184                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555555140     93824992235840       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe730     140737488348976        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffea38` and is now `0x0`. `rsi` was `0xb8` and is now `0x7fffffffe730`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe730     140737488348976        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555140`. `inc` adds 1, and now it holds `0x555555555141`.
- **Registers:**  `rbx` was `0x555555555140` and is now `0x555555555141`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe730     140737488348976        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555141`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555141 − 0x55555555514d = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe730     140737488348976        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe730     140737488348976        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555141
0x555555555141 <Sample.Sample_Start+1>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555141
0x555555555141 <Sample.Sample_Start+1>:    0x05
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555141`. That is the address: `0x555555555141`. It takes the small number `5` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rsi` was `0x7fffffffe730` and is now `0x5`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555141`: `05`. The lowest byte stands first. Reading does not change them.

#### Step 15 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555141     93824992235841       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x5` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555141`. `inc` adds 1, and now it holds `0x555555555142`.
- **Registers:**  `rbx` was `0x555555555141` and is now `0x555555555142`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555142`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555142 − 0x55555555514d = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555142
0x555555555142 <Sample.Sample_Start+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555142
0x555555555142 <Sample.Sample_Start+2>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555142`. That is the address: `0x555555555142`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555142`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555142     93824992235842         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555142`. `inc` adds 1, and now it holds `0x555555555143`.
- **Registers:**  `rbx` was `0x555555555142` and is now `0x555555555143`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555143`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555143 − 0x55555555514d = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555143
0x555555555143 <Sample.Sample_Start+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555143
0x555555555143 <Sample.Sample_Start+3>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555143`. That is the address: `0x555555555143`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555143`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 29 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555143     93824992235843         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555143`. `inc` adds 1, and now it holds `0x555555555144`.
- **Registers:**  `rbx` was `0x555555555143` and is now `0x555555555144`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555144`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555144 − 0x55555555514d = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555144
0x555555555144 <Sample.Sample_Start+4>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555144
0x555555555144 <Sample.Sample_Start+4>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555144`. That is the address: `0x555555555144`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555144`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 36 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555144     93824992235844         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555144`. `inc` adds 1, and now it holds `0x555555555145`.
- **Registers:**  `rbx` was `0x555555555144` and is now `0x555555555145`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555145`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555145 − 0x55555555514d = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555145
0x555555555145 <Sample.Sample_Start+5>:    0xb9
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0xb9               185                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555145
0x555555555145 <Sample.Sample_Start+5>:    0xb9
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555145`. That is the address: `0x555555555145`. It takes the small number `0xb9` (with a sign that is -71) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 185 (in hex `0xb9`).
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0xb9`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555145`: `b9`. The lowest byte stands first. Reading does not change them.

#### Step 43 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0xb9               185                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555145     93824992235845         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xb9` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555145`. `inc` adds 1, and now it holds `0x555555555146`.
- **Registers:**  `rbx` was `0x555555555145` and is now `0x555555555146`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555146`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555146 − 0x55555555514d = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555146
0x555555555146 <Sample.Sample_Start+6>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555146
0x555555555146 <Sample.Sample_Start+6>:    0x05
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555146`. That is the address: `0x555555555146`. It takes the small number `5` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x5`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555146`: `05`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555146     93824992235846         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x5` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555146`. `inc` adds 1, and now it holds `0x555555555147`.
- **Registers:**  `rbx` was `0x555555555146` and is now `0x555555555147`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555147`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555147 − 0x55555555514d = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555147
0x555555555147 <Sample.Sample_Start+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555147
0x555555555147 <Sample.Sample_Start+7>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555147`. That is the address: `0x555555555147`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555147`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555147     93824992235847         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555147`. `inc` adds 1, and now it holds `0x555555555148`.
- **Registers:**  `rbx` was `0x555555555147` and is now `0x555555555148`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555148`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555148 − 0x55555555514d = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555148
0x555555555148 <Sample.Sample_Start+8>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555148
0x555555555148 <Sample.Sample_Start+8>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555148`. That is the address: `0x555555555148`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555148`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 64 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555148     93824992235848         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555148`. `inc` adds 1, and now it holds `0x555555555149`.
- **Registers:**  `rbx` was `0x555555555148` and is now `0x555555555149`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555555149`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x555555555149 − 0x55555555514d = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555555149
0x555555555149 <Sample.Sample_Start+9>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x555555555149
0x555555555149 <Sample.Sample_Start+9>:    0x00
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555555149`. That is the address: `0x555555555149`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555555149`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 71 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555555149     93824992235849         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x0` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x555555555149`. `inc` adds 1, and now it holds `0x55555555514a`.
- **Registers:**  `rbx` was `0x555555555149` and is now `0x55555555514a`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x55555555514a`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x55555555514a − 0x55555555514d = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x55555555514a
0x55555555514a <Sample.Sample_Start+10>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x55555555514a
0x55555555514a <Sample.Sample_Start+10>:    0x01
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555514a`. That is the address: `0x55555555514a`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0x1`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555514a`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514a     93824992235850         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x1` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x55555555514a`. `inc` adds 1, and now it holds `0x55555555514b`.
- **Registers:**  `rbx` was `0x55555555514a` and is now `0x55555555514b`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x55555555514b`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x55555555514b − 0x55555555514d = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x55555555514b
0x55555555514b <Sample.Sample_Start+11>:    0xc8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x55555555514b
0x55555555514b <Sample.Sample_Start+11>:    0xc8
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555514b`. That is the address: `0x55555555514b`. It takes the small number `0xc8` (with a sign that is -56) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0xc8`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555514b`: `c8`. The lowest byte stands first. Reading does not change them.

#### Step 85 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514b     93824992235851         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xc8` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x55555555514b`. `inc` adds 1, and now it holds `0x55555555514c`.
- **Registers:**  `rbx` was `0x55555555514b` and is now `0x55555555514c`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x55555555514c`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x55555555514c − 0x55555555514d = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555162     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555162`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 104, line 66: `lea rdi, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next>:    lea    rdi,[rip+0x2ea7]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555169     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558010`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 104, line 67: `movzx esi, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x55555555514c
0x55555555514c <Sample.Sample_Start+12>:    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0xc3               195                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516c     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/1xb 0x55555555514c
0x55555555514c <Sample.Sample_Start+12>:    0xc3
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555555514c`. That is the address: `0x55555555514c`. It takes the small number `0xc3` (with a sign that is -61) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 195 (in hex `0xc3`).
- **Registers:**  `rsi` was `0x7fffffffe731` and is now `0xc3`. `rip` was `0x555555555169` and is now `0x55555555516c`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555514c`: `c3`. The lowest byte stands first. Reading does not change them.

#### Step 92 of 104, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Next+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0xc3               195                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555516e     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 104, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514c     93824992235852         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
* rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555173     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0xc3` and is now `0x7fffffffe731`. `rdi` was `0x555555558010` and is now `0x7fffffffe700`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 bd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 104, line 70: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+17>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x55555555514d     93824992235853         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555176     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x55555555514c`. `inc` adds 1, and now it holds `0x55555555514d`.
- **Registers:**  `rbx` was `0x55555555514c` and is now `0x55555555514d`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 104, line 71: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Next+20>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555179     <main.main_Next+23>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x55555555514d`, with `r12`, which holds `0x55555555514d`. Secretly it subtracts: 0x55555555514d − 0x55555555514d = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 104, line 72: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+23>:    jne    0x555555555162 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555517b     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`75 e7`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 104, line 73: `lea rdi, [Text_End]`

*load address of the new line*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+25>:    lea    rdi,[rip+0x2e94]        # 0x555555558016
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558016     93824992247830         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555182     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558016` goes into `rdi`. This is the address of `Text_End`.
- **Registers:**  `rdi` was `0x7fffffffe700` and is now `0x555555558016`. `rip` was `0x55555555517b` and is now `0x555555555182`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 104, line 74: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Next+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558016     93824992247830         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555184     <main.main_Next+34>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 104, line 75: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+34>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555189
(gdb) continue
(gdb) info registers
* rax 0x1                1                    * r9  0x4                4                      cs     0x33               51
  rbx 0x55555555514d     93824992235853       * r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x555555555189     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rdi` was `0x555555558016` and is now `0x7fffffffe700`. `r9` was `0x0` and is now `0x4`. `r10` was `0x1` and is now `0x555555558016`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`e8 a7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 104, line 77: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe8e0     0x7fffffffe8e0       * rip    0x55555555518b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e0:    0x0000000000000000    0x00007fffffffea28
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 104, line 78: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555514d     93824992235853         es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8e8     0x7fffffffe8e8       * rip    0x55555555518f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8e8:    0x00007fffffffea28    0x0000000000000000
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x000055555555514d    0x00007fffffffe960
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe8e0`. The processor calculates 0x7fffffffe8e0 + 8 = 0x7fffffffe8e8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe8e0` and is now `0x7fffffffe8e8`. `rip` was `0x55555555518b` and is now `0x55555555518f`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 102 of 104, line 79: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x55555555514d     93824992235853         r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f0     0x7fffffffe8f0       * rip    0x555555555191     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffea28`. Then `rsp` becomes 8 larger: `0x7fffffffe8e8` becomes `0x7fffffffe8f0`.
- **Registers:**  `rsp` was `0x7fffffffe8e8` and is now `0x7fffffffe8f0`. `r12` was `0x55555555514d` and is now `0x7fffffffea28`. `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8e8`. There stood `28 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 103 of 104, line 80: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
* rbx 0x0                0                      r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe8f8     0x7fffffffe8f8       * rip    0x555555555192     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8f8:    0x00007ffff7c2a601    0x00007fffffffe9e0
0x7fffffffe908:    0x00007fffffffea28    0x00000001f7fc0000
0x7fffffffe918:    0x000055555555514d    0x00007fffffffe960
0x7fffffffe928:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe8f0` becomes `0x7fffffffe8f8`.
- **Registers:**  `rbx` was `0x55555555514d` and is now `0x0`. `rsp` was `0x7fffffffe8f0` and is now `0x7fffffffe8f8`. `rip` was `0x555555555191` and is now `0x555555555192`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8f0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 104 of 104, line 81: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x4                4                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555558016     93824992247830         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffea28     140737488349736        es     0x0                0
  rsi 0x7fffffffe731     140737488348977        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe700     140737488348928        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe9a0     0x7fffffffe9a0         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe900     0x7fffffffe900       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe900:    0x00007fffffffe9e0    0x00007fffffffea28
0x7fffffffe910:    0x00000001f7fc0000    0x000055555555514d
0x7fffffffe920:    0x00007fffffffe960    0x00007ffff7fe2d46
0x7fffffffe930:    0x0000000000000000    0x7753f5905044adad
(gdb) x/8xb 0x555555558010
0x555555558010:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe8f8` and is now `0x7fffffffe900`. `rip` was `0x555555555192` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe8f8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**4 lines did not run.** Nothing in our recording leads there. You find the words for each line above:

`44` `mov eax, 5`<br>`45` `mov ecx, 5`<br>`46` `add eax, ecx`<br>`47` `ret`

---

## More Programs

The extra book [14-encoding.pdf](../textbook/steps/14-encoding.pdf) shows the steps of the other programs of this chapter, too: `broken` (3), `decode` (4), `fixed` (3), `handmade` (4).

[Back to Week 18](WEEK018.md)
