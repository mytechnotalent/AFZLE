# Week 26a: Every Line and Every Step in GDB

This is the second notebook of [Week 26](WEEK026.md), *Multiplying: imul, mul and Results in Two Registers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `wide.asm`: the source code

```nasm
;
; FILE: wide.asm
;
; DESCRIPTION:
; Multiplies two large numbers in three ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LARGE                         equ 3000000000                    ; a number near the end of 32 bits

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Short:
  db        "imul eax   %u", 10, 0                              ; line for 32 bits
Text_Pair:
  db        "mul        %08X %08X", 10, 0                       ; line for the two halves
Text_Long:
  db        "imul rax   %llu", 10, 0                            ; line for 64 bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies 3,000,000,000 by 4.
;
; @details 32 bits are too few, two times 32 bits or 64 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Short:
  lea       rdi, [Text_Short]                                   ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      eax, eax, 4                                         ; multiply, the front is lost
  mov       esi, eax                                            ; load the result
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pair:
  mov       eax, LARGE                                          ; load the large number
  mov       ecx, 4                                              ; load 4
  mul       ecx                                                 ; multiply into edx and eax
  mov       esi, edx                                            ; load the upper half
  mov       edx, eax                                            ; load the lower half
  lea       rdi, [Text_Pair]                                    ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
.main_Long:
  lea       rdi, [Text_Long]                                    ; load address of the line
  mov       eax, LARGE                                          ; load the large number
  imul      rax, rax, 4                                         ; multiply with 64 bits
  mov       rsi, rax                                            ; load the result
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
| 18       | `LARGE equ 3000000000`                                    | It gives a number a name: `LARGE` means `3000000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text_Short:`                                             | A name for the memory that follows. In the code, `Text_Short` is the address of its first byte, and `[Text_Short]` is what lies there. |
| 26       | `db "imul eax %u", 10, 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Pair:`                                              | A name for the memory that follows. In the code, `Text_Pair` is the address of its first byte, and `[Text_Pair]` is what lies there. |
| 28       | `db "mul %08X %08X", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Long:`                                              | A name for the memory that follows. In the code, `Text_Long` is the address of its first byte, and `[Text_Long]` is what lies there. |
| 30       | `db "imul rax %llu", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 46       | `main:`                                                   | The function `main` begins here. What it does: Multiplies 3,000,000,000 by 4. |
| 47       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 48       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `.main_Short:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Short`. |
| 50       | `lea rdi, [Text_Short]`                                   | It works out the address of `Text_Short` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov eax, LARGE`                                          | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 52       | `imul eax, eax, 4`                                        | It multiplies the number in `eax` by 4 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 53       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 54       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 55       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 56       | `.main_Pair:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pair`. |
| 57       | `mov eax, LARGE`                                          | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 58       | `mov ecx, 4`                                              | It puts the number 4 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 59       | `mul ecx`                                                 | It multiplies `eax` by the number in `ecx`. The product can be twice as long, so it needs two registers: the lower half goes into `eax`, the upper half into `edx`. The old number in `edx` is gone. |
| 60       | `mov esi, edx`                                            | It copies the number in `edx` into `esi`. `edx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 61       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `lea rdi, [Text_Pair]`                                    | It works out the address of `Text_Pair` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `.main_Long:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Long`. |
| 66       | `lea rdi, [Text_Long]`                                    | It works out the address of `Text_Long` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov eax, LARGE`                                          | It puts the number `LARGE` (that is 3000000000) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 68       | `imul rax, rax, 4`                                        | It multiplies the number in `rax` by 4 and puts the product into `rax`. CF and OF become 1 if the product does not fit. |
| 69       | `mov rsi, rax`                                            | It copies the number in `rax` into `rsi`. `rax` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 73       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 74       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 75       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `wide` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK026
$ nasm -f elf64 wide.asm
$ gcc wide.o -o wide
$ gdb -q ./wide
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 26 wide
```

#### Step 1 of 24, line 48: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main.main_Short>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 24, line 50: `lea rdi, [Text_Short]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Short>:    lea    rdi,[rip+0x2ec5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514b     <main.main_Short+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Short`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 24, line 51: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Short+7>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main.main_Short+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0xb2d05e00`. `rip` was `0x55555555514b` and is now `0x555555555150`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 24, line 52: `imul eax, eax, 4`

*multiply, the front is lost*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Short+12>:    imul   eax,eax,0x4
(gdb) stepi
(gdb) info registers
* rax 0xcb417800         3410065408             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Short+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies with a sign: 0xb2d05e00 × 4 = -884901888. The result goes into `eax`.
- **Registers:**  `rax` was `0xb2d05e00` and is now `0xcb417800`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`6b c0 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the result did not fit. The other flags have no meaning after `imul`. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 5 of 24, line 53: `mov esi, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Short+15>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0xcb417800         3410065408             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555155     <main.main_Short+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0xcb417800` (with a sign that is -884901888). Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0xcb417800`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 54: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Short+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0xcb417800         3410065408             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Short+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xcb417800` (with a sign that is -884901888).
- **Registers:**  `rax` was `0xcb417800` and is now `0x0`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 7 of 24, line 55: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Short+19>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555515c
(gdb) continue
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Pair>    gs_base 0x0                0
* r8  0x16               22                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0xcb417800` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x16`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555157` and is now `0x55555555515c`. The instruction is 5 bytes long (`e8 d4 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 24, line 57: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Pair>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555161     <main.main_Pair+5>   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held 22 (in hex `0x16`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x16` and is now `0xb2d05e00`. `rip` was `0x55555555515c` and is now `0x555555555161`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 24, line 58: `mov ecx, 4`

*load 4*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Pair+5>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xb2d05e00         3000000000             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555166     <main.main_Pair+10>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x4`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 24, line 59: `mul ecx`

*multiply into edx and eax*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Pair+10>:    mul    ecx
(gdb) stepi
(gdb) info registers
* rax 0xcb417800         3410065408             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555168     <main.main_Pair+12>   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies `eax` with `ecx`: 0xb2d05e00 × 4. The result can be twice as long, so it gets two registers: the lower part is in `rax` (`0xcb417800`) and the upper part is in `rdx` (`2`).
- **Registers:**  `rax` was `0xb2d05e00` and is now `0xcb417800`. `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555555166` and is now `0x555555555168`. The instruction is 2 bytes long (`f7 e1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 1: the upper part is needed. The other flags have no meaning now. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 11 of 24, line 60: `mov esi, edx`

*load the upper half*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Pair+12>:    mov    esi,edx
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main.main_Pair+14>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `esi`. The number is `2`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `edx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x2`. `rip` was `0x555555555168` and is now `0x55555555516a`. The instruction is 2 bytes long (`89 d6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 12 of 24, line 61: `mov edx, eax`

*load the lower half*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Pair+14>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xcb417800         3410065408             r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Pair+16>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0xcb417800` (with a sign that is -884901888). Before, `edx` held `2`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x2` and is now `0xcb417800`. `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 13 of 24, line 62: `lea rdi, [Text_Pair]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Pair+16>:    lea    rdi,[rip+0x2eac]        # 0x55555555801f
(gdb) stepi
(gdb) info registers
  rax 0xcb417800         3410065408             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xcb417800         3410065408             r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Pair+23>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10a87            [ CF PF SF IF OF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801f` goes into `rdi`. This is the address of `Text_Pair`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801f`. `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Pair+23>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x4                4                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xcb417800         3410065408             r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801f     93824992247839         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555175     <main.main_Pair+25>   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xcb417800` (with a sign that is -884901888).
- **Registers:**  `rax` was `0xcb417800` and is now `0x0`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 15 of 24, line 64: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Pair+25>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555517a
(gdb) continue
(gdb) info registers
* rax 0x1d               29                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517a     <main.main_Long>    gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1d`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0xcb417800` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe801`. `rdi` was `0x55555555801f` and is now `0x7fffffffe7d0`. `r8` was `0x16` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555175` and is now `0x55555555517a`. The instruction is 5 bytes long (`e8 b6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 24, line 66: `lea rdi, [Text_Long]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Long>:    lea    rdi,[rip+0x2eb4]        # 0x555555558035
(gdb) stepi
(gdb) info registers
  rax 0x1d               29                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Long+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558035` goes into `rdi`. This is the address of `Text_Long`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558035`. `rip` was `0x55555555517a` and is now `0x555555555181`. The instruction is 7 bytes long (`48 8d 3d b4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 67: `mov eax, LARGE`

*load the large number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Long+7>:    mov    eax,0xb2d05e00
(gdb) stepi
(gdb) info registers
* rax 0xb2d05e00         3000000000             r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Long+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It puts the number `0xb2d05e00` into `eax`. That fills 4 bytes. Before, `eax` held 29 (in hex `0x1d`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1d` and is now `0xb2d05e00`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`b8 00 5e d0 b2`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 24, line 68: `imul rax, rax, 4`

*multiply with 64 bits*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Long+12>:    imul   rax,rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x2cb417800        12000000000            r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Long+16>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It multiplies with a sign: 0xb2d05e00 × 4 = 0x2cb417800. The result goes into `rax`.
- **Registers:**  `rax` was `0xb2d05e00` and is now `0x2cb417800`. `rip` was `0x555555555186` and is now `0x55555555518a`. The instruction is 4 bytes long (`48 6b c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 24, line 69: `mov rsi, rax`

*load the result*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Long+16>:    mov    rsi,rax
(gdb) stepi
(gdb) info registers
  rax 0x2cb417800        12000000000            r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2cb417800        12000000000            r13 0x1                1                      fs     0x0                0
  rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Long+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rsi`. The number is `0x2cb417800`. Before, `rsi` held `0x7fffffffe801`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x2cb417800`. `rip` was `0x55555555518a` and is now `0x55555555518d`. The instruction is 3 bytes long (`48 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 24, line 70: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Long+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2cb417800        12000000000            r13 0x1                1                      fs     0x0                0
  rdi 0x555555558035     93824992247861         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Long+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xcb417800` (with a sign that is -884901888).
- **Registers:**  `rax` was `0x2cb417800` and is now `0x0`. `rip` was `0x55555555518d` and is now `0x55555555518f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 24, line 71: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Long+21>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555194
(gdb) continue
(gdb) info registers
* rax 0x17               23                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555194     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 23 (in hex `0x17`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x17`. `rsi` was `0x2cb417800` and is now `0x7fffffffe801`. `rdi` was `0x555555558035` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518f` and is now `0x555555555194`. The instruction is 5 bytes long (`e8 9c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 24, line 73: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x555555558018:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x555555558020:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x555555558028:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x555555558030:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x555555558038:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x555555558040:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 23 (in hex `0x17`).
- **Registers:**  `rax` was `0x17` and is now `0x0`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 22 of the 24 steps of `wide`.** You find all of them in the extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf).

The other steps follow in [Week 27a](../WEEK027/WEEK027a.md).

---

## More Programs

The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) shows the steps of the other programs of this chapter, too: `broken` (7), `change` (12), `crash` (4), `digits` (11), `fixed` (9), `gaps` (5), `order` (6), `seconds` (4), `tile` (11), `trace` (10).

[Back to Week 26](WEEK026.md)
