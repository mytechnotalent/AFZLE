# Week 40a: Every Line and Every Step in GDB

This is the second notebook of [Week 40](WEEK040.md), *Text on the Screen: printf, System Calls and Color*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `formats.asm`: the source code

```nasm
;
; FILE: formats.asm
;
; DESCRIPTION:
; Shows one number in many ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 65                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Decimal:
  db        "%%d    [%d]", 10, 0                                ; decimal
Text_Wide:
  db        "%%6d   [%6d]", 10, 0                               ; six places
Text_Left:
  db        "%%-6d  [%-6d]", 10, 0                              ; six places, at the left
Text_Zeros:
  db        "%%06d  [%06d]", 10, 0                              ; six places with zeros
Text_Hex:
  db        "%%X    [%X]", 10, 0                                ; hex
Text_Letter:
  db        "%%c    [%c]", 10, 0                                ; letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Hands the same number to printf six times.
;
; @details Only the text decides what appears.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Text_Decimal]                                 ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Wide]                                    ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Left]                                    ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Zeros]                                   ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Hex]                                     ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Letter]                                  ; load address of the line
  mov       esi, NUMBER                                         ; load the number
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
| 18       | `NUMBER equ 65`                                           | It gives a number a name: `NUMBER` means `65` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text_Decimal:`                                           | A name for the memory that follows. In the code, `Text_Decimal` is the address of its first byte, and `[Text_Decimal]` is what lies there. |
| 26       | `db "%%d [%d]", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Wide:`                                              | A name for the memory that follows. In the code, `Text_Wide` is the address of its first byte, and `[Text_Wide]` is what lies there. |
| 28       | `db "%%6d [%6d]", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Left:`                                              | A name for the memory that follows. In the code, `Text_Left` is the address of its first byte, and `[Text_Left]` is what lies there. |
| 30       | `db "%%-6d [%-6d]", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Zeros:`                                             | A name for the memory that follows. In the code, `Text_Zeros` is the address of its first byte, and `[Text_Zeros]` is what lies there. |
| 32       | `db "%%06d [%06d]", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `Text_Hex:`                                               | A name for the memory that follows. In the code, `Text_Hex` is the address of its first byte, and `[Text_Hex]` is what lies there. |
| 34       | `db "%%X [%X]", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 35       | `Text_Letter:`                                            | A name for the memory that follows. In the code, `Text_Letter` is the address of its first byte, and `[Text_Letter]` is what lies there. |
| 36       | `db "%%c [%c]", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                                                   | The function `main` begins here. What it does: Hands the same number to printf six times. |
| 53       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `lea rdi, [Text_Decimal]`                                 | It works out the address of `Text_Decimal` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `lea rdi, [Text_Wide]`                                    | It works out the address of `Text_Wide` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 61       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 62       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `lea rdi, [Text_Left]`                                    | It works out the address of `Text_Left` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 65       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `lea rdi, [Text_Zeros]`                                   | It works out the address of `Text_Zeros` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 71       | `lea rdi, [Text_Hex]`                                     | It works out the address of `Text_Hex` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 73       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 74       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `lea rdi, [Text_Letter]`                                  | It works out the address of `Text_Letter` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 65) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 80       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `formats` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK040
$ nasm -f elf64 formats.asm
$ gcc formats.o -o formats
$ gdb -q ./formats
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 40 formats
```

#### Step 1 of 28, line 54: `sub rsp, 8`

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
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 55: `lea rdi, [Text_Decimal]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    lea    rdi,[rip+0x2ec5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514b     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Decimal`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 56: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555514b <main+11>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x41`. `rip` was `0x55555555514b` and is now `0x555555555150`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 28, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555150 <main+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main+18>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555152 <main+18>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main+23>           gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x41` and is now `0x2`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555152` and is now `0x555555555157`. The instruction is 5 bytes long (`e8 d9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 28, line 59: `lea rdi, [Text_Wide]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555157 <main+23>:    lea    rdi,[rip+0x2ebf]        # 0x55555555801d
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main+30>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801d` goes into `rdi`. This is the address of `Text_Wide`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801d`. `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`48 8d 3d bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 28, line 60: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515e <main+30>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main+35>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `2`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x41`. `rip` was `0x55555555515e` and is now `0x555555555163`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 28, line 61: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555163 <main+35>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801d     93824992247837         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main+37>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 28, line 62: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555165 <main+37>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main+42>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rsi` was `0x41` and is now `0x7fffffffe801`. `rdi` was `0x55555555801d` and is now `0x7fffffffe7d0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555165` and is now `0x55555555516a`. The instruction is 5 bytes long (`e8 c6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 28, line 63: `lea rdi, [Text_Left]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516a <main+42>:    lea    rdi,[rip+0x2eba]        # 0x55555555802b
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <main+49>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802b` goes into `rdi`. This is the address of `Text_Left`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802b`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 3d ba 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 64: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555171 <main+49>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main+54>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x41`. `rip` was `0x555555555171` and is now `0x555555555176`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 28, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555176 <main+54>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555802b     93824992247851         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main+56>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555178 <main+56>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main+61>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rsi` was `0x41` and is now `0x7fffffffe801`. `rdi` was `0x55555555802b` and is now `0x7fffffffe7d0`. `r10` was `0x1` and is now `0x0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 28, line 67: `lea rdi, [Text_Zeros]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517d <main+61>:    lea    rdi,[rip+0x2eb6]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555184     <main+68>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_Zeros`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x55555555517d` and is now `0x555555555184`. The instruction is 7 bytes long (`48 8d 3d b6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 28, line 68: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555184 <main+68>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main+73>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x41`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 69: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555189 <main+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main+75>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 70: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518b <main+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555190     <main+80>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rsi` was `0x41` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`e8 a0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 28, line 71: `lea rdi, [Text_Hex]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555190 <main+80>:    lea    rdi,[rip+0x2eb2]        # 0x555555558049
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558049     93824992247881         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555197     <main+87>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558049` goes into `rdi`. This is the address of `Text_Hex`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558049`. `rip` was `0x555555555190` and is now `0x555555555197`. The instruction is 7 bytes long (`48 8d 3d b2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 28, line 72: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555197 <main+87>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558049     93824992247881         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519c     <main+92>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x41`. `rip` was `0x555555555197` and is now `0x55555555519c`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 28, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519c <main+92>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558049     93824992247881         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519e     <main+94>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 28, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+94>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a3     <main+99>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rsi` was `0x41` and is now `0x7fffffffe801`. `rdi` was `0x555555558049` and is now `0x7fffffffe7d0`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`e8 8d fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 28, line 75: `lea rdi, [Text_Letter]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <main+99>:    lea    rdi,[rip+0x2eac]        # 0x555555558056
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558056     93824992247894         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551aa     <main+106>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558056` goes into `rdi`. This is the address of `Text_Letter`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558056`. `rip` was `0x5555555551a3` and is now `0x5555555551aa`. The instruction is 7 bytes long (`48 8d 3d ac 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 28, line 76: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main+106>:    mov    esi,0x41
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558056     93824992247894         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551af     <main+111>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 65 (in hex `0x41`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x41`. `rip` was `0x5555555551aa` and is now `0x5555555551af`. The instruction is 5 bytes long (`be 41 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551af <main+111>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558056     93824992247894         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b1     <main+113>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x5555555551af` and is now `0x5555555551b1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 78: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+113>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551b6
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b6     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xa`. `rsi` was `0x41` and is now `0x7fffffffe801`. `rdi` was `0x555555558056` and is now `0x7fffffffe7d0`. `r10` was `0x1` and is now `0xffffffff`. `rip` was `0x5555555551b1` and is now `0x5555555551b6`. The instruction is 5 bytes long (`e8 7a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 80: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b8     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x5555555551b6` and is now `0x5555555551b8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551bc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551b8` and is now `0x5555555551bc`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 82: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551bc <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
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
0x7fffffffe9f0:    0x0000000000000000    0x85e003f01b99c01c
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551bc` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `direct.asm`: the source code

```nasm
;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes text without any library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

WRITE                         equ 1                             ; number of the system call
SCREEN                        equ 1                             ; number of the screen

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "Straight to the system.", 10                       ; no 0 at the end
Text_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks Linux itself to write.
;
; @details The system wants to know how many bytes there are.
;
; @param   None
; @retval  eax  0
;
main:
.main_Write:
  mov       eax, WRITE                                          ; what the kernel should do
  mov       edi, SCREEN                                         ; place 1: where to
  lea       rsi, [Text]                                         ; place 2: address of the text
  mov       edx, Text_End-Text                                  ; place 3: how many bytes
  syscall                                                       ; ask the kernel
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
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
| 16       | `WRITE equ 1`                                             | It gives a number a name: `WRITE` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 17       | `SCREEN equ 1`                                            | It gives a number a name: `SCREEN` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 25       | `db "Straight to the system.", 10`                        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. |
| 26       | `Text_End:`                                               | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                                   | The function `main` begins here. What it does: Asks Linux itself to write. |
| 43       | `.main_Write:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Write`. |
| 44       | `mov eax, WRITE`                                          | It puts the number `WRITE` (that is 1) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 45       | `mov edi, SCREEN`                                         | It puts the number `SCREEN` (that is 1) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 46       | `lea rsi, [Text]`                                         | It works out the address of `Text` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 47       | `mov edx, Text_End-Text`                                  | It puts the number `Text_End-Text` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 48       | `syscall`                                                 | It asks the Linux kernel for a service. `rax` says which one, and `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9` hold the parameters. The answer comes back in `rax`. `rcx` and `r11` are destroyed. |
| 49       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 50       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 51       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 57       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `direct` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK040
$ nasm -f elf64 direct.asm
$ gcc direct.o -o direct
$ gdb -q ./direct
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555130 in main ()
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x1
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 40 direct
```

#### Step 1 of 7, line 44: `mov eax, WRITE`

*what the kernel should do*

```text
(gdb) x/i $rip
=> 0x555555555130 <main>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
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
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1`. `rip` was `0x555555555130` and is now `0x555555555135`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 7, line 45: `mov edi, SCREEN`

*place 1: where to*

```text
(gdb) x/i $rip
=> 0x555555555135 <main+5>:    mov    edi,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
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
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It puts the number `1` into `edi`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555135` and is now `0x55555555513a`. The instruction is 5 bytes long (`bf 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 7, line 46: `lea rsi, [Text]`

*place 2: address of the text*

```text
(gdb) x/i $rip
=> 0x55555555513a <main+10>:    lea    rsi,[rip+0x2ecf]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555141     <main+17>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rsi`. This is the address of `Text`.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x55555555513a` and is now `0x555555555141`. The instruction is 7 bytes long (`48 8d 35 cf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 7, line 47: `mov edx, Text_End-Text`

*place 3: how many bytes*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+17>:    mov    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557df8     93824992247288         r11 0x203              515                    ds     0x0                0
* rdx 0x18               24                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555146     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It puts the number 24 (in hex `0x18`) into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x18`. `rip` was `0x555555555141` and is now `0x555555555146`. The instruction is 5 bytes long (`ba 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 7, line 48: `syscall`

*ask the kernel*

```text
(gdb) x/i $rip
=> 0x555555555146 <main+22>:    syscall
(gdb) stepi
(gdb) info registers
* rax 0x18               24                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555555555148     93824992235848       * r11 0x346              838                    ds     0x0                0
  rdx 0x18               24                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555148     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It calls Linux itself, without any library. `rax` says which service we want: 1 is `write`, and it writes bytes to a file or the terminal. The values stand in `rdi`, `rsi`, `rdx`, `r10`, `r8` and `r9`. When Linux comes back, `rax` holds the answer: 24 (in hex `0x18`). `rcx` and `r11` were used by the processor itself: they hold the way back and the flags.
- **Registers:**  `rax` was `0x1` and is now `0x18`. `rcx` was `0x555555557df8` and is now `0x555555555148`. `r11` was `0x203` and is now `0x346`. `rip` was `0x555555555146` and is now `0x555555555148`. The instruction is 2 bytes long (`0f 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 7, line 50: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555148 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555148     93824992235848         r11 0x346              838                    ds     0x0                0
  rdx 0x18               24                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555514a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555130    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 7, line 51: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Pop_Registers+2>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555555148     93824992235848         r11 0x346              838                    ds     0x0                0
  rdx 0x18               24                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557df8     93824992247288         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555130
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xa41a3ec81b263884
(gdb) x/24xb 0x555555558010
0x555555558010:    0x53    0x74    0x72    0x61    0x69    0x67    0x68    0x74
0x555555558018:    0x20    0x74    0x6f    0x20    0x74    0x68    0x65    0x20
0x555555558020:    0x73    0x79    0x73    0x74    0x65    0x6d    0x2e    0x0a
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555514a` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Writes in red, green and blue.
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
Text:
  db        27, "[31mred ", 27, "[32mgreen ", 27, "[34mblue"    ; three colors
  db        27, "[0m normal", 10, 0                             ; back to normal

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a text with secret signs in it.
;
; @details Byte 27 tells the terminal that an order follows.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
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
| 23       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db 27, "[31mred ", 27, "[32mgreen ", 27, "[34mblue"`     | It writes text into memory. `db` means 1 byte for each letter. |
| 25       | `db 27, "[0m normal", 10, 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `main:`                                                   | The function `main` begins here. What it does: Shows a text with secret signs in it. |
| 42       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 43       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 44       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 47       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 48       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 49       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 50       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 56       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK040
$ nasm -f elf64 colors.asm
$ gcc colors.o -o colors
$ gdb -q ./colors
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 40 colors
```

#### Step 1 of 7, line 43: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555144     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 7, line 44: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    lea    rdi,[rip+0x2ec5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 7, line 45: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555514b <main+11>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514d     <main+13>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 7, line 46: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555514d <main+13>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555152
(gdb) continue
(gdb) info registers
* rax 0x29               41                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x29               41                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x29`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x7fffffffe810`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x29`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555514d` and is now `0x555555555152`. The instruction is 5 bytes long (`e8 de fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 7, line 48: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 41 (in hex `0x29`).
- **Registers:**  `rax` was `0x29` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 7, line 49: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555158     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555154` and is now `0x555555555158`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 7, line 50: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Pop_Registers+6>:    ret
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
  r8  0x29               41                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xb9484f8718fd578d
(gdb) x/42xb 0x555555558010
0x555555558010:    0x1b    0x5b    0x33    0x31    0x6d    0x72    0x65    0x64
0x555555558018:    0x20    0x1b    0x5b    0x33    0x32    0x6d    0x67    0x72
0x555555558020:    0x65    0x65    0x6e    0x20    0x1b    0x5b    0x33    0x34
0x555555558028:    0x6d    0x62    0x6c    0x75    0x65    0x1b    0x5b    0x30
0x555555558030:    0x6d    0x20    0x6e    0x6f    0x72    0x6d    0x61    0x6c
0x555555558038:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555158` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `length.asm`: the source code

```nasm
;
; FILE: length.asm
;
; DESCRIPTION:
; Counts letters and draws a line of the same length.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "ASSEMBLER FROM ZERO", 0                            ; title to show
Text:
  db        "%s", 10, 0                                         ; line for a text

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letters of a text.
;
; @details It walks until it finds the 0 at the end.
;
; @param   rdi  address of the text
; @retval  eax  how many letters
;
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rdi+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a title with a line below it.
;
; @details The line always fits, even if you change the title.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Title:
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Title]                                        ; load address of the title
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Count:
  lea       rdi, [Title]                                        ; load address of the title
  call      Length                                              ; count its letters
  mov       ebx, eax                                            ; keep the count
.main_Line:
  mov       edi, '='                                            ; load the letter
  call      putchar wrt ..plt                                   ; draw one piece
  dec       ebx                                                 ; one piece less
  jnz       .main_Line                                          ; repeat for the whole length
.main_End:
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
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
| 15       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 25       | `db "ASSEMBLER FROM ZERO", 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "%s", 10, 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `Length:`                                                 | The function `Length` begins here. What it does: Counts the letters of a text. |
| 44       | `.Length_Start:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Start`. |
| 45       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 46       | `.Length_Next:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Next`. |
| 47       | `cmp byte [rdi+rax], 0`                                   | It compares the number in memory at the address in `rdi` plus `rax` (1 byte) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 48       | `je .Length_Done`                                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Length_Done`. If no, it simply goes on with the next line. |
| 49       | `inc eax`                                                 | It adds 1 to `eax` (4 bytes). Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 50       | `jmp .Length_Next`                                        | It jumps to `.Length_Next`, always, without a question. The program goes on there. No flag changes. |
| 51       | `.Length_Done:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Length_Done`. |
| 52       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 62       | `main:`                                                   | The function `main` begins here. What it does: Shows a title with a line below it. |
| 63       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 64       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `.main_Title:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Title`. |
| 66       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `lea rsi, [Title]`                                        | It works out the address of `Title` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `.main_Count:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Count`. |
| 71       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `call Length`                                             | It calls the function `Length`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Length`. When `Length` is done, its `ret` comes back to the next line. What `Length` does: Counts the letters of a text. |
| 73       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 74       | `.main_Line:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Line`. |
| 75       | `mov edi, '='`                                            | It puts the letter = (code 61) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 76       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `dec ebx`                                                 | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 78       | `jnz .main_Line`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Line`. If no, it simply goes on with the next line. |
| 79       | `.main_End:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_End`. |
| 80       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 81       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 82       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 83       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 84       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 91       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `length` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK040
$ nasm -f elf64 length.asm
$ gcc length.o -o length
$ gdb -q ./length
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515d in main ()
(gdb) x/i $rip
=> 0x55555555515d <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 40 length
```

#### Step 1 of 169, line 64: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555515d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Title>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515d` and is now `0x55555555515e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 169, line 66: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Title>:    lea    rdi,[rip+0x2ebf]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Title+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558024`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d bf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 169, line 67: `lea rsi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Title+7>:    lea    rsi,[rip+0x2ea4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Title+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rsi`. This is the address of `Title`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x555555558010`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 35 a4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 169, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Title+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Title+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x55555555516e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 169, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Title+16>:    call   0x555555555040 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555173
(gdb) continue
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Count>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x555555558010` and is now `0x3`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`e8 cd fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 169, line 71: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Count>:    lea    rdi,[rip+0x2e96]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517a     <main.main_Count+7>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558010`. `rip` was `0x555555555173` and is now `0x55555555517a`. The instruction is 7 bytes long (`48 8d 3d 96 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 169, line 72: `call Length`

*count its letters*

```text
(gdb) x/i $rip
=> 0x55555555517a <main.main_Count+7>:    call   0x555555555150 <Length.Length_Start>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555150     <Length.Length_Star…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555517f`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Length`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517a` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `7f 51 55 55 55 55 00 00`. As a number that is `0x55555555517f`.

#### Step 8 of 169, line 45: `xor eax, eax`

*no letter is counted yet*

```text
(gdb) x/i $rip
=> 0x555555555150 <Length.Length_Start>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x555555555150` and is now `0x555555555152`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558010
0x555555558010:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558010
0x555555558010:    0x41
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `0`. It calculates `rdi+rax` and gets `0x555555558010`. That is the place that we call `Title`. `cmp` compares the memory at `[rdi+rax]`, which holds 65 (in hex `0x41`), with the number `0`. Secretly it subtracts: 65 − 0 = 65. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Title`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 10 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558011
0x555555558011:    0x53
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558011
0x555555558011:    0x53
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `1`. It calculates `rdi+rax` and gets `0x555555558011`. That is the place that we call `Title+1`. `cmp` compares the memory at `[rdi+rax]`, which holds 83 (in hex `0x53`), with the number `0`. Secretly it subtracts: 83 − 0 = 83. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Title+1`): `53`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558012
0x555555558012:    0x53
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558012
0x555555558012:    0x53
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `2`. It calculates `rdi+rax` and gets `0x555555558012`. That is the place that we call `Title+2`. `cmp` compares the memory at `[rdi+rax]`, which holds 83 (in hex `0x53`), with the number `0`. Secretly it subtracts: 83 − 0 = 83. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Title+2`): `53`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rax` was `0x2` and is now `0x3`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558013
0x555555558013:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558013
0x555555558013:    0x45
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `3`. It calculates `rdi+rax` and gets `0x555555558013`. That is the place that we call `Title+3`. `cmp` compares the memory at `[rdi+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Title+3`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rax` was `0x3` and is now `0x4`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558014
0x555555558014:    0x4d
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558014
0x555555558014:    0x4d
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `4`. It calculates `rdi+rax` and gets `0x555555558014`. That is the place that we call `Title+4`. `cmp` compares the memory at `[rdi+rax]`, which holds 77 (in hex `0x4d`), with the number `0`. Secretly it subtracts: 77 − 0 = 77. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Title+4`): `4d`. The lowest byte stands first. Reading does not change them.

#### Step 26 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rax` was `0x4` and is now `0x5`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558015
0x555555558015:    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558015
0x555555558015:    0x42
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `5`. It calculates `rdi+rax` and gets `0x555555558015`. That is the place that we call `Title+5`. `cmp` compares the memory at `[rdi+rax]`, which holds 66 (in hex `0x42`), with the number `0`. Secretly it subtracts: 66 − 0 = 66. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Title+5`): `42`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rax` was `0x5` and is now `0x6`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558016
0x555555558016:    0x4c
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558016
0x555555558016:    0x4c
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `6`. It calculates `rdi+rax` and gets `0x555555558016`. That is the place that we call `Title+6`. `cmp` compares the memory at `[rdi+rax]`, which holds 76 (in hex `0x4c`), with the number `0`. Secretly it subtracts: 76 − 0 = 76. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Title+6`): `4c`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `rax` was `0x6` and is now `0x7`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558017
0x555555558017:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558017
0x555555558017:    0x45
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `7`. It calculates `rdi+rax` and gets `0x555555558017`. That is the place that we call `Title+7`. `cmp` compares the memory at `[rdi+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Title+7`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `rax` was `0x7` and is now `0x8`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558018
0x555555558018:    0x52
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558018
0x555555558018:    0x52
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `8`. It calculates `rdi+rax` and gets `0x555555558018`. That is the place that we call `Title+8`. `cmp` compares the memory at `[rdi+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Title+8`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 42 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `8`. `inc` adds 1, and now it holds `9`.
- **Registers:**  `rax` was `0x8` and is now `0x9`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558019
0x555555558019:    0x20
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558019
0x555555558019:    0x20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds `9`. It calculates `rdi+rax` and gets `0x555555558019`. That is the place that we call `Title+9`. `cmp` compares the memory at `[rdi+rax]`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558019` (`Title+9`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 46 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held `9`. `inc` adds 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rax` was `0x9` and is now `0xa`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0x46
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0x46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 10 (in hex `0xa`). It calculates `rdi+rax` and gets `0x55555555801a`. That is the place that we call `Title+10`. `cmp` compares the memory at `[rdi+rax]`, which holds 70 (in hex `0x46`), with the number `0`. Secretly it subtracts: 70 − 0 = 70. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801a` (`Title+10`): `46`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 10 (in hex `0xa`). `inc` adds 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xa` and is now `0xb`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801b
0x55555555801b:    0x52
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801b
0x55555555801b:    0x52
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 11 (in hex `0xb`). It calculates `rdi+rax` and gets `0x55555555801b`. That is the place that we call `Title+11`. `cmp` compares the memory at `[rdi+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801b` (`Title+11`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 11 (in hex `0xb`). `inc` adds 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xb` and is now `0xc`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801c
0x55555555801c:    0x4f
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801c
0x55555555801c:    0x4f
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 12 (in hex `0xc`). It calculates `rdi+rax` and gets `0x55555555801c`. That is the place that we call `Title+12`. `cmp` compares the memory at `[rdi+rax]`, which holds 79 (in hex `0x4f`), with the number `0`. Secretly it subtracts: 79 − 0 = 79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Title+12`): `4f`. The lowest byte stands first. Reading does not change them.

#### Step 58 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 12 (in hex `0xc`). `inc` adds 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xc` and is now `0xd`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801d
0x55555555801d:    0x4d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801d
0x55555555801d:    0x4d
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 13 (in hex `0xd`). It calculates `rdi+rax` and gets `0x55555555801d`. That is the place that we call `Title+13`. `cmp` compares the memory at `[rdi+rax]`, which holds 77 (in hex `0x4d`), with the number `0`. Secretly it subtracts: 77 − 0 = 77. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801d` (`Title+13`): `4d`. The lowest byte stands first. Reading does not change them.

#### Step 62 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 13 (in hex `0xd`). `inc` adds 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xd` and is now `0xe`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801e
0x55555555801e:    0x20
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801e
0x55555555801e:    0x20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 14 (in hex `0xe`). It calculates `rdi+rax` and gets `0x55555555801e`. That is the place that we call `Title+14`. `cmp` compares the memory at `[rdi+rax]`, which holds 32 (in hex `0x20`), with the number `0`. Secretly it subtracts: 32 − 0 = 32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801e` (`Title+14`): `20`. The lowest byte stands first. Reading does not change them.

#### Step 66 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 14 (in hex `0xe`). `inc` adds 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xe` and is now `0xf`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x55555555801f
0x55555555801f:    0x5a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x55555555801f
0x55555555801f:    0x5a
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 15 (in hex `0xf`). It calculates `rdi+rax` and gets `0x55555555801f`. That is the place that we call `Title+15`. `cmp` compares the memory at `[rdi+rax]`, which holds 90 (in hex `0x5a`), with the number `0`. Secretly it subtracts: 90 − 0 = 90. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801f` (`Title+15`): `5a`. The lowest byte stands first. Reading does not change them.

#### Step 70 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 15 (in hex `0xf`). `inc` adds 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rax` was `0xf` and is now `0x10`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558020
0x555555558020:    0x45
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558020
0x555555558020:    0x45
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 16 (in hex `0x10`). It calculates `rdi+rax` and gets `0x555555558020`. That is the place that we call `Title+16`. `cmp` compares the memory at `[rdi+rax]`, which holds 69 (in hex `0x45`), with the number `0`. Secretly it subtracts: 69 − 0 = 69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Title+16`): `45`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `inc` adds 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `rax` was `0x10` and is now `0x11`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558021
0x555555558021:    0x52
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558021
0x555555558021:    0x52
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 17 (in hex `0x11`). It calculates `rdi+rax` and gets `0x555555558021`. That is the place that we call `Title+17`. `cmp` compares the memory at `[rdi+rax]`, which holds 82 (in hex `0x52`), with the number `0`. Secretly it subtracts: 82 − 0 = 82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558021` (`Title+17`): `52`. The lowest byte stands first. Reading does not change them.

#### Step 78 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 17 (in hex `0x11`). `inc` adds 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x11` and is now `0x12`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558022
0x555555558022:    0x4f
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558022
0x555555558022:    0x4f
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 18 (in hex `0x12`). It calculates `rdi+rax` and gets `0x555555558022`. That is the place that we call `Title+18`. `cmp` compares the memory at `[rdi+rax]`, which holds 79 (in hex `0x4f`), with the number `0`. Secretly it subtracts: 79 − 0 = 79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558022` (`Title+18`): `4f`. The lowest byte stands first. Reading does not change them.

#### Step 82 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555158     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`74 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 169, line 49: `inc eax`

*count the letter*

```text
(gdb) x/i $rip
=> 0x555555555158 <Length.Length_Next+6>:    inc    eax
(gdb) stepi
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515a     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `eax` held 18 (in hex `0x12`). `inc` adds 1, and now it holds 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x12` and is now `0x13`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`ff c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 169, line 50: `jmp .Length_Next`

*look at the next one*

```text
(gdb) x/i $rip
=> 0x55555555515a <Length.Length_Next+8>:    jmp    0x555555555152 <Length.Length_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Length.Length_Next>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.Length_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 169, line 47: `cmp byte [rdi+rax], 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x555555555152 <Length.Length_Next>:    cmp    BYTE PTR [rdi+rax*1],0x0
(gdb) x/1xb 0x555555558023
0x555555558023:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555156     <Length.Length_Next…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/1xb 0x555555558023
0x555555558023:    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `rax` holds 19 (in hex `0x13`). It calculates `rdi+rax` and gets `0x555555558023`. That is the place that we call `Title+19`. `cmp` compares the memory at `[rdi+rax]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555156`. The instruction is 4 bytes long (`80 3c 07 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558023` (`Title+19`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 86 of 169, line 48: `je .Length_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x555555555156 <Length.Length_Next+4>:    je     0x55555555515c <Length.Length_Done>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555515c     <Length.Length_Done>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555517f    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515d    0x00007fffffffea20
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Length_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555515c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 169, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555515c <Length.Length_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517f     <main.main_Count+12>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555517f`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515c` and is now `0x55555555517f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `7f 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 88 of 169, line 73: `mov ebx, eax`

*keep the count*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Count+12>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x13               19                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 19 (in hex `0x13`). Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x13`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x13               19                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0x55558010`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x13               19                     r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555559025     93824992251941         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x3d`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x3` and is now `0x555555559025`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0x12               18                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559025     93824992251941         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 19 (in hex `0x13`). `dec` subtracts 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `rbx` was `0x13` and is now `0x12`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x12               18                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559025     93824992251941         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x12               18                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559025     93824992251941         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x12               18                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x555555559025` and is now `0x555555559026`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0x11               17                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 18 (in hex `0x12`). `dec` subtracts 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `rbx` was `0x12` and is now `0x11`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x11               17                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x11               17                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559026     93824992251942         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x11               17                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555559027     93824992251943         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x555555559026` and is now `0x555555559027`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0x10               16                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559027     93824992251943         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 17 (in hex `0x11`). `dec` subtracts 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rbx` was `0x11` and is now `0x10`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559027     93824992251943         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559027     93824992251943         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555559028     93824992251944         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x555555559027` and is now `0x555555559028`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xf                15                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559028     93824992251944         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 16 (in hex `0x10`). `dec` subtracts 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rbx` was `0x10` and is now `0xf`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559028     93824992251944         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559028     93824992251944         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555559029     93824992251945         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x555555559028` and is now `0x555555559029`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xe                14                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559029     93824992251945         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 15 (in hex `0xf`). `dec` subtracts 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rbx` was `0xf` and is now `0xe`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559029     93824992251945         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555559029     93824992251945         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555902a     93824992251946         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x555555559029` and is now `0x55555555902a`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xd                13                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902a     93824992251946         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 14 (in hex `0xe`). `dec` subtracts 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rbx` was `0xe` and is now `0xd`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902a     93824992251946         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902a     93824992251946         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555902b     93824992251947         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x55555555902a` and is now `0x55555555902b`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xc                12                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902b     93824992251947         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 13 (in hex `0xd`). `dec` subtracts 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rbx` was `0xd` and is now `0xc`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902b     93824992251947         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902b     93824992251947         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555902c     93824992251948         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x55555555902b` and is now `0x55555555902c`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 119 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xb                11                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902c     93824992251948         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rbx` was `0xc` and is now `0xb`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902c     93824992251948         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902c     93824992251948         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555902d     93824992251949         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x55555555902c` and is now `0x55555555902d`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 169, line 77: `dec ebx`

*one piece less*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Line+10>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
* rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902d     93824992251949         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main.main_Line+12>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** `ebx` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rbx` was `0xb` and is now `0xa`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 169, line 78: `jnz .main_Line`

*repeat for the whole length*

```text
(gdb) x/i $rip
=> 0x55555555518d <main.main_Line+12>:    jne    0x555555555181 <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902d     93824992251949         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Line>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555181`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 169, line 75: `mov edi, '='`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Line>:    mov    edi,0x3d
(gdb) stepi
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55555555902d     93824992251949         r13 0x1                1                      fs     0x0                0
* rdi 0x3d               61                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555186     <main.main_Line+5>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It puts the number 61 (in hex `0x3d`) into `edi`. That fills 4 bytes. Before, `edi` held `0xf7e13580`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x3d`. `rip` was `0x555555555181` and is now `0x555555555186`. The instruction is 5 bytes long (`bf 3d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 169, line 76: `call putchar wrt ..plt`

*draw one piece*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Line+5>:    call   0x555555555030 <putchar@plt>
(gdb) nexti
(gdb) info registers
  rax 0x3d               61                     r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555902e     93824992251950         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518b     <main.main_Line+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x53    0x53    0x45    0x4d    0x42    0x4c    0x45
0x555555558018:    0x52    0x20    0x46    0x52    0x4f    0x4d    0x20    0x5a
0x555555558020:    0x45    0x52    0x4f    0x00    0x25    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 61 (in hex `0x3d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x55555555902d` and is now `0x55555555902e`. `rdi` was `0x3d` and is now `0x7ffff7e13580`. `rip` was `0x555555555186` and is now `0x55555555518b`. The instruction is 5 bytes long (`e8 a5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 126 of the 169 steps of `length`.** You find all of them in the extra book [28-output.pdf](../textbook/steps/28-output.pdf).

---

## More Programs

The extra book [28-output.pdf](../textbook/steps/28-output.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `checker` (601), `fixed` (8), `healthbar` (291), `order` (9), `scores` (19).

[Back to Week 40](WEEK040.md)
