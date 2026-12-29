# Week 13a: Every Line and Every Step in GDB

This is the second notebook of [Week 13](WEEK013.md), *Linux, Memory and Your Program: Kernel, Processes and Virtual Memory*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `where.asm`: the source code

```nasm
;
; FILE: where.asm
;
; DESCRIPTION:
; Shows at which addresses the parts of a program lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEAP_BYTES                    equ 64                            ; bytes that we want from the heap

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Code:
  db        "code   %p", 10, 0                                  ; line for the code
Text_Data:
  db        "data   %p", 10, 0                                  ; line for the data
Text_Room:
  db        "room   %p", 10, 0                                  ; line for the empty room
Text_Heap:
  db        "heap   %p", 10, 0                                  ; line for the heap
Text_Stack:
  db        "stack  %p", 10, 0                                  ; line for the stack

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Room:
  resb      16                                                  ; 16 bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows five addresses.
;
; @details One line for the code, the data, the empty room, the heap and the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Code:
  lea       rdi, [Text_Code]                                    ; load address of the line
  lea       rsi, [main]                                         ; load address of the code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Data:
  lea       rdi, [Text_Data]                                    ; load address of the line
  lea       rsi, [Text_Code]                                    ; load address of the data
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Room:
  lea       rdi, [Text_Room]                                    ; load address of the line
  lea       rsi, [Room]                                         ; load address of the empty room
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Heap:
  mov       edi, HEAP_BYTES                                     ; load the number of bytes
  call      malloc wrt ..plt                                    ; get them
  lea       rdi, [Text_Heap]                                    ; load address of the line
  mov       rsi, rax                                            ; load address of the new bytes
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Stack:
  lea       rdi, [Text_Stack]                                   ; load address of the line
  mov       rsi, rsp                                            ; load address of the stack top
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
| 14       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `HEAP_BYTES equ 64`                                       | It gives a number a name: `HEAP_BYTES` means `64` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Code:`                                              | A name for the memory that follows. In the code, `Text_Code` is the address of its first byte, and `[Text_Code]` is what lies there. |
| 27       | `db "code %p", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 28       | `Text_Data:`                                              | A name for the memory that follows. In the code, `Text_Data` is the address of its first byte, and `[Text_Data]` is what lies there. |
| 29       | `db "data %p", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Text_Room:`                                              | A name for the memory that follows. In the code, `Text_Room` is the address of its first byte, and `[Text_Room]` is what lies there. |
| 31       | `db "room %p", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `Text_Heap:`                                              | A name for the memory that follows. In the code, `Text_Heap` is the address of its first byte, and `[Text_Heap]` is what lies there. |
| 33       | `db "heap %p", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Stack:`                                             | A name for the memory that follows. In the code, `Text_Stack` is the address of its first byte, and `[Text_Stack]` is what lies there. |
| 35       | `db "stack %p", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 42       | `Room:`                                                   | A name for the memory that follows. In the code, `Room` is the address of its first byte, and `[Room]` is what lies there. |
| 43       | `resb 16`                                                 | It reserves room in memory: `16` times 1 byte. It is 0 when the program starts. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Shows five addresses. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `.main_Code:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Code`. |
| 63       | `lea rdi, [Text_Code]`                                    | It works out the address of `Text_Code` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea rsi, [main]`                                         | It works out the address of `main` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `.main_Data:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Data`. |
| 68       | `lea rdi, [Text_Data]`                                    | It works out the address of `Text_Data` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `lea rsi, [Text_Code]`                                    | It works out the address of `Text_Code` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `.main_Room:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Room`. |
| 73       | `lea rdi, [Text_Room]`                                    | It works out the address of `Text_Room` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `lea rsi, [Room]`                                         | It works out the address of `Room` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 77       | `.main_Heap:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Heap`. |
| 78       | `mov edi, HEAP_BYTES`                                     | It puts the number `HEAP_BYTES` (that is 64) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 79       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gets memory from the heap. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `lea rdi, [Text_Heap]`                                    | It works out the address of `Text_Heap` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `mov rsi, rax`                                            | It copies the number in `rax` into `rsi`. `rax` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 82       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 83       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 84       | `.main_Stack:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Stack`. |
| 85       | `lea rdi, [Text_Stack]`                                   | It works out the address of `Text_Stack` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `mov rsi, rsp`                                            | It copies the number in `rsp` into `rsi`. `rsp` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 87       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 88       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 89       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 90       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 91       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 92       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 98       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `where` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK013
$ nasm -f elf64 where.asm
$ gcc where.o -o where
$ gdb -q ./where
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555150 in main ()
(gdb) x/i $rip
=> 0x555555555150 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 13 where
```

#### Step 1 of 26, line 61: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Code>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555150` and is now `0x555555555154`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 26, line 63: `lea rdi, [Text_Code]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Code>:    lea    rdi,[rip+0x2eb5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main.main_Code+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Code`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555154` and is now `0x55555555515b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 26, line 64: `lea rsi, [main]`

*load address of the code*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Code+7>:    lea    rsi,[rip+0xffffffffffffffee]        # 0x555555555150 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555555150     93824992235856         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main.main_Code+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555150` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x555555555150`. `rip` was `0x55555555515b` and is now `0x555555555162`. The instruction is 7 bytes long (`48 8d 35 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 26, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Code+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555555150     93824992235856         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555164     <main.main_Code+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555162` and is now `0x555555555164`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 26, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Code+16>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555169
(gdb) continue
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Data>    gs_base 0x0                0
* r8  0x16               22                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x555555555150` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x16`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555164` and is now `0x555555555169`. The instruction is 5 bytes long (`e8 c7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 26, line 68: `lea rdi, [Text_Data]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Data>:    lea    rdi,[rip+0x2eab]        # 0x55555555801b
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Data+7>   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801b` goes into `rdi`. This is the address of `Text_Data`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801b`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 3d ab 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 26, line 69: `lea rsi, [Text_Code]`

*load address of the data*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Data+7>:    lea    rsi,[rip+0x2e99]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Data+14>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rsi`. This is the address of `Text_Code`.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x555555558010`. `rip` was `0x555555555170` and is now `0x555555555177`. The instruction is 7 bytes long (`48 8d 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 26, line 70: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Data+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801b     93824992247835         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Data+16>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x555555555177` and is now `0x555555555179`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 26, line 71: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Data+16>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555517e
(gdb) continue
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Room>    gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rsi` was `0x555555558010` and is now `0x7fffffffe801`. `rdi` was `0x55555555801b` and is now `0x7fffffffe7d0`. `r8` was `0x16` and is now `0x0`. `r10` was `0x1010` and is now `0xffffffff`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555179` and is now `0x55555555517e`. The instruction is 5 bytes long (`e8 b2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 26, line 73: `lea rdi, [Text_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Room>:    lea    rdi,[rip+0x2ea1]        # 0x555555558026
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Room+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558026` goes into `rdi`. This is the address of `Text_Room`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558026`. `rip` was `0x55555555517e` and is now `0x555555555185`. The instruction is 7 bytes long (`48 8d 3d a1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 26, line 74: `lea rsi, [Room]`

*load address of the empty room*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Room+7>:    lea    rsi,[rip+0x2ec0]        # 0x55555555804c
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55555555804c     93824992247884         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558026     93824992247846         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518c     <main.main_Room+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x64    0x65    0x20    0x20    0x20    0x25
0x555555558018:    0x70    0x0a    0x00    0x64    0x61    0x74    0x61    0x20
0x555555558020:    0x20    0x20    0x25    0x70    0x0a    0x00    0x72    0x6f
0x555555558028:    0x6f    0x6d    0x20    0x20    0x20    0x25    0x70    0x0a
0x555555558030:    0x00    0x68    0x65    0x61    0x70    0x20    0x20    0x20
0x555555558038:    0x25    0x70    0x0a    0x00    0x73    0x74    0x61    0x63
0x555555558040:    0x6b    0x20    0x20    0x25    0x70    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804c` goes into `rsi`. This is the address of `Text_Stack+16`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x55555555804c`. `rip` was `0x555555555185` and is now `0x55555555518c`. The instruction is 7 bytes long (`48 8d 35 c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 11 of the 26 steps of `where`.** You find all of them in the extra book [11-system.pdf](../textbook/steps/11-system.pdf).

The other steps follow in [Week 14a](../WEEK014/WEEK014a.md).

---

[Back to Week 13](WEEK013.md)
