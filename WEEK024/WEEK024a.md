# Week 24a: Every Line and Every Step in GDB

This is the second notebook of [Week 24](WEEK024.md), *Reading and Writing Memory: Names, Addresses and Square Brackets*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `sizes.asm`: the source code

```nasm
;
; FILE: sizes.asm
;
; DESCRIPTION:
; Reads the same address with four sizes.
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
Number:
  dq        0x1122334455667788                                  ; eight bytes
Text_Byte:
  db        "byte   %02X", 10, 0                                ; line for one byte
Text_Word:
  db        "word   %04X", 10, 0                                ; line for two bytes
Text_Dword:
  db        "dword  %08X", 10, 0                                ; line for four bytes
Text_Qword:
  db        "qword  %016llX", 10, 0                             ; line for eight bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one, two, four and eight bytes.
;
; @details The address is always the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Show:
  lea       rdi, [Text_Byte]                                    ; load address of the line
  movzx     esi, byte [Number]                                  ; read one byte
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Word]                                    ; load address of the line
  movzx     esi, word [Number]                                  ; read two bytes
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Dword]                                   ; load address of the line
  mov       esi, [Number]                                       ; read four bytes
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Qword]                                   ; load address of the line
  mov       rsi, [Number]                                       ; read eight bytes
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
| 23       | `Number:`                                                 | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 24       | `dq 0x1122334455667788`                                   | It writes a number into memory. `dq` means 8 bytes for each number. |
| 25       | `Text_Byte:`                                              | A name for the memory that follows. In the code, `Text_Byte` is the address of its first byte, and `[Text_Byte]` is what lies there. |
| 26       | `db "byte %02X", 10, 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Word:`                                              | A name for the memory that follows. In the code, `Text_Word` is the address of its first byte, and `[Text_Word]` is what lies there. |
| 28       | `db "word %04X", 10, 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Dword:`                                             | A name for the memory that follows. In the code, `Text_Dword` is the address of its first byte, and `[Text_Dword]` is what lies there. |
| 30       | `db "dword %08X", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Qword:`                                             | A name for the memory that follows. In the code, `Text_Qword` is the address of its first byte, and `[Text_Qword]` is what lies there. |
| 32       | `db "qword %016llX", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                                                   | The function `main` begins here. What it does: Reads one, two, four and eight bytes. |
| 49       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 51       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 52       | `lea rdi, [Text_Byte]`                                    | It works out the address of `Text_Byte` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `movzx esi, byte [Number]`                                | It copies the number in memory at the place that is called `Number` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 54       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 55       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 56       | `lea rdi, [Text_Word]`                                    | It works out the address of `Text_Word` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `movzx esi, word [Number]`                                | It copies the number in memory at the place that is called `Number` (2 bytes) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 58       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 60       | `lea rdi, [Text_Dword]`                                   | It works out the address of `Text_Dword` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov esi, [Number]`                                       | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 62       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 64       | `lea rdi, [Text_Qword]`                                   | It works out the address of `Text_Qword` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov rsi, [Number]`                                       | It goes to the memory at the place that is called `Number`, reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `sizes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK024
$ nasm -f elf64 sizes.asm
$ gcc sizes.o -o sizes
$ gdb -q ./sizes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 24 sizes
```

#### Step 1 of 20, line 50: `sub rsp, 8`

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
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555144     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 20, line 52: `lea rdi, [Text_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Show>:    lea    rdi,[rip+0x2ecd]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text_Byte`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d cd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 20, line 53: `movzx esi, byte [Number]`

*read one byte*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Show+7>:    movzx  esi,BYTE PTR [rip+0x2ebe]        # 0x555555558010
(gdb) x/1xb 0x555555558010
0x555555558010:    0x88
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x88               136                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Show+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0x88
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. It takes the small number `0x88` (with a sign that is -120) from the memory at `[Number]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 136 (in hex `0x88`).
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x88`. `rip` was `0x55555555514b` and is now `0x555555555152`. The instruction is 7 bytes long (`0f b6 35 be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `88`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 20, line 54: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Show+14>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x88               136                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Show+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 20, line 55: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Show+16>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main.main_Show+21>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xa`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x88` and is now `0x1`. `rdi` was `0x555555558018` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555154` and is now `0x555555555159`. The instruction is 5 bytes long (`e8 d7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 20, line 56: `lea rdi, [Text_Word]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Show+21>:    lea    rdi,[rip+0x2ec5]        # 0x555555558025
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main.main_Show+28>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558025` goes into `rdi`. This is the address of `Text_Word`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558025`. `rip` was `0x555555555159` and is now `0x555555555160`. The instruction is 7 bytes long (`48 8d 3d c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 20, line 57: `movzx esi, word [Number]`

*read two bytes*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Show+28>:    movzx  esi,WORD PTR [rip+0x2ea9]        # 0x555555558010
(gdb) x/2xb 0x555555558010
0x555555558010:    0x88    0x77
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7788             30600                  r13 0x1                1                      fs     0x0                0
  rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Show+35>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/2xb 0x555555558010
0x555555558010:    0x88    0x77
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. It takes the small number 30600 (in hex `0x7788`) from the memory at `[Number]` (2 bytes) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 30600 (in hex `0x7788`).
- **Registers:**  `rsi` was `0x1` and is now `0x7788`. `rip` was `0x555555555160` and is now `0x555555555167`. The instruction is 7 bytes long (`0f b7 35 a9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `88 77`. The lowest byte stands first. Reading does not change them. As a number that is 30600 (in hex `0x7788`).

#### Step 8 of 20, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Show+35>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7788             30600                  r13 0x1                1                      fs     0x0                0
  rdi 0x555555558025     93824992247845         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main.main_Show+37>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 20, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Show+37>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516e     <main.main_Show+42>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xc`. `rsi` was `0x7788` and is now `0x7fffffffe811`. `rdi` was `0x555555558025` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 20, line 60: `lea rdi, [Text_Dword]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Show+42>:    lea    rdi,[rip+0x2ebd]        # 0x555555558032
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558032     93824992247858         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555175     <main.main_Show+49>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558032` goes into `rdi`. This is the address of `Text_Dword`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558032`. `rip` was `0x55555555516e` and is now `0x555555555175`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 20, line 61: `mov esi, [Number]`

*read four bytes*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Show+49>:    mov    esi,DWORD PTR [rip+0x2e95]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55667788         1432778632             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558032     93824992247858         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Show+55>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. It copies 4 bytes from the memory at `[Number]` into `esi`. The number is `0x55667788`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x55667788`. `rip` was `0x555555555175` and is now `0x55555555517b`. The instruction is 6 bytes long (`8b 35 95 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `88 77 66 55`. The lowest byte stands first. Reading does not change them. As a number that is `0x55667788`.

#### Step 12 of 20, line 62: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Show+55>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55667788         1432778632             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558032     93824992247858         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Show+57>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 12 (in hex `0xc`).
- **Registers:**  `rax` was `0xc` and is now `0x0`. `rip` was `0x55555555517b` and is now `0x55555555517d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 20, line 63: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Show+57>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555182     <main.main_Show+62>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x10`. `rsi` was `0x55667788` and is now `0x7fffffffe811`. `rdi` was `0x555555558032` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517d` and is now `0x555555555182`. The instruction is 5 bytes long (`e8 ae fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 20, line 64: `lea rdi, [Text_Qword]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Show+62>:    lea    rdi,[rip+0x2eb6]        # 0x55555555803f
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Show+69>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803f` goes into `rdi`. This is the address of `Text_Qword`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x55555555803f`. `rip` was `0x555555555182` and is now `0x555555555189`. The instruction is 7 bytes long (`48 8d 3d b6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 20, line 65: `mov rsi, [Number]`

*read eight bytes*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Show+69>:    mov    rsi,QWORD PTR [rip+0x2e80]        # 0x555555558010
(gdb) x/8xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1122334455667788 1234605616436508552    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555190     <main.main_Show+76>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/8xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Number`. It copies 8 bytes from the memory at `[Number]` into `rsi`. The number is `0x1122334455667788`. Before, `rsi` held `0x7fffffffe811`. That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x1122334455667788`. `rip` was `0x555555555189` and is now `0x555555555190`. The instruction is 7 bytes long (`48 8b 35 80 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `88 77 66 55 44 33 22 11`. The lowest byte stands first. Reading does not change them. As a number that is `0x1122334455667788`.

#### Step 16 of 20, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Show+76>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1122334455667788 1234605616436508552    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555192     <main.main_Show+78>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x555555555190` and is now `0x555555555192`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 20, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555192 <main.main_Show+78>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555197
(gdb) continue
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rsi` was `0x1122334455667788` and is now `0x7fffffffe811`. `rdi` was `0x55555555803f` and is now `0x7fffffffe7e0`. `rip` was `0x555555555192` and is now `0x555555555197`. The instruction is 5 bytes long (`e8 99 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 20, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555199     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x555555555197` and is now `0x555555555199`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 20, line 70: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555199` and is now `0x55555555519d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 20, line 71: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xac8872e0c231f245
(gdb) x/63xb 0x555555558010
0x555555558010:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x555555558018:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x555555558020:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x555555558028:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x555555558030:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x555555558038:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x555555558040:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x555555558048:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555519d` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

The other steps follow in [Week 25a](../WEEK025/WEEK025a.md).

---

## More Programs

The extra book [19-data.pdf](../textbook/steps/19-data.pdf) shows the steps of the other programs of this chapter, too: `broken` (4), `fixed` (5), `gaps` (3), `order` (5), `player` (9), `swap` (6), `trace` (9).

[Back to Week 24](WEEK024.md)
