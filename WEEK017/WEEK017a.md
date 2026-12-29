# Week 17a: Every Line and Every Step in GDB

This is the second notebook of [Week 17](WEEK017.md), *Registers: One Box, Many Names from rax down to al*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `names.asm`: the source code

```nasm
;
; FILE: names.asm
;
; DESCRIPTION:
; Shows the names of one register, from 64 bits down to 8.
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
Text_Rbx:
  db        "rbx  %016llX", 10, 0                               ; line for all 64 bits
Text_Ebx:
  db        "ebx  %08X", 10, 0                                  ; line for the lower 32 bits
Text_Bx:
  db        "bx   %04X", 10, 0                                  ; line for the lower 16 bits
Text_Bh:
  db        "bh   %02X", 10, 0                                  ; line for bits 8 to 15
Text_Bl:
  db        "bl   %02X", 10, 0                                  ; line for the lowest byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one register under five names.
;
; @details rbx never changes. Only the name decides which bits are read.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
.main_Show:
  lea       rdi, [Text_Rbx]                                     ; load address of the line
  mov       rsi, rbx                                            ; load 64 bits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Ebx]                                     ; load address of the line
  mov       esi, ebx                                            ; load 32 bits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Bx]                                      ; load address of the line
  movzx     esi, bx                                             ; load 16 bits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Bh]                                      ; load address of the line
  movzx     esi, bh                                             ; load bits 8 to 15
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Bl]                                      ; load address of the line
  movzx     esi, bl                                             ; load 8 bits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Rbx:`                                               | A name for the memory that follows. In the code, `Text_Rbx` is the address of its first byte, and `[Text_Rbx]` is what lies there. |
| 24       | `db "rbx %016llX", 10, 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Ebx:`                                               | A name for the memory that follows. In the code, `Text_Ebx` is the address of its first byte, and `[Text_Ebx]` is what lies there. |
| 26       | `db "ebx %08X", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Bx:`                                                | A name for the memory that follows. In the code, `Text_Bx` is the address of its first byte, and `[Text_Bx]` is what lies there. |
| 28       | `db "bx %04X", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Bh:`                                                | A name for the memory that follows. In the code, `Text_Bh` is the address of its first byte, and `[Text_Bh]` is what lies there. |
| 30       | `db "bh %02X", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Bl:`                                                | A name for the memory that follows. In the code, `Text_Bl` is the address of its first byte, and `[Text_Bl]` is what lies there. |
| 32       | `db "bl %02X", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                                                   | The function `main` begins here. What it does: Shows one register under five names. |
| 49       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `mov rbx, 0x1122334455667788`                             | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 52       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 53       | `lea rdi, [Text_Rbx]`                                     | It works out the address of `Text_Rbx` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 55       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 57       | `lea rdi, [Text_Ebx]`                                     | It works out the address of `Text_Ebx` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `lea rdi, [Text_Bx]`                                      | It works out the address of `Text_Bx` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `movzx esi, bx`                                           | It copies the number in `bx` (2 bytes) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `lea rdi, [Text_Bh]`                                      | It works out the address of `Text_Bh` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `movzx esi, bh`                                           | It copies the number in `bh` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 67       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `lea rdi, [Text_Bl]`                                      | It works out the address of `Text_Bl` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `movzx esi, bl`                                           | It copies the number in `bl` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `names` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK017
$ nasm -f elf64 names.asm
$ gcc names.o -o names
$ gdb -q ./names
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 17 names
```

#### Step 1 of 25, line 50: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 25, line 51: `mov rbx, 0x1122334455667788`

*fill all 64 bits*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x1122334455667788 1234605616436508552    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514b     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0`. That old number is gone now.
- **Registers:**  `rbx` was `0x0` and is now `0x1122334455667788`. `rip` was `0x555555555141` and is now `0x55555555514b`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 25, line 53: `lea rdi, [Text_Rbx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Show>:    lea    rdi,[rip+0x2ebe]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Rbx`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555514b` and is now `0x555555555152`. The instruction is 7 bytes long (`48 8d 3d be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 25, line 54: `mov rsi, rbx`

*load 64 bits*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Show+7>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1122334455667788 1234605616436508552    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555155     <main.main_Show+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x1122334455667788`. Before, `rsi` held `0x7fffffffeae8`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x1122334455667788`. `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 25, line 55: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Show+10>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1122334455667788 1234605616436508552    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Show+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 25, line 56: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Show+12>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552  * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Show+17>   gs_base 0x0                0
* r8  0x16               22                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x1122334455667788` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x16`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555157` and is now `0x55555555515c`. The instruction is 5 bytes long (`e8 d4 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 25, line 57: `lea rdi, [Text_Ebx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Show+17>:    lea    rdi,[rip+0x2ebb]        # 0x55555555801e
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Show+24>   gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801e` goes into `rdi`. This is the address of `Text_Ebx`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801e`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`48 8d 3d bb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 25, line 58: `mov esi, ebx`

*load 32 bits*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Show+24>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x55667788         1432778632             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Show+26>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0x55667788`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x55667788`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 25, line 59: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Show+26>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x55667788         1432778632             r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801e     93824992247838         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Show+28>   gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x555555555165` and is now `0x555555555167`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 25, line 60: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Show+28>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552  * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Show+33>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rsi` was `0x55667788` and is now `0x7fffffffe801`. `rdi` was `0x55555555801e` and is now `0x7fffffffe7d0`. `r8` was `0x16` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555167` and is now `0x55555555516c`. The instruction is 5 bytes long (`e8 c4 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 25, line 61: `lea rdi, [Text_Bx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Show+33>:    lea    rdi,[rip+0x2eb6]        # 0x555555558029
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558029     93824992247849         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Show+40>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558029` goes into `rdi`. This is the address of `Text_Bx`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558029`. `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`48 8d 3d b6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 25, line 62: `movzx esi, bx`

*load 16 bits*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Show+40>:    movzx  esi,bx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7788             30600                  r13 0x1                1                      fs     0x0                0
  rdi 0x555555558029     93824992247849         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_Show+43>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number 30600 (in hex `0x7788`) from `bx` (2 bytes) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 30600 (in hex `0x7788`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x7788`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`0f b7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 25, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Show+43>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7788             30600                  r13 0x1                1                      fs     0x0                0
  rdi 0x555555558029     93824992247849         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main.main_Show+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 25, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Show+45>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main.main_Show+50>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xa`. `rsi` was `0x7788` and is now `0x7fffffffe801`. `rdi` was `0x555555558029` and is now `0x7fffffffe7d0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 25, line 65: `lea rdi, [Text_Bh]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Show+50>:    lea    rdi,[rip+0x2eb0]        # 0x555555558034
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555184     <main.main_Show+57>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558034` goes into `rdi`. This is the address of `Text_Bh`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558034`. `rip` was `0x55555555517d` and is now `0x555555555184`. The instruction is 7 bytes long (`48 8d 3d b0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 25, line 66: `movzx esi, bh`

*load bits 8 to 15*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Show+57>:    movzx  esi,bh
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x77               119                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Show+60>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number 119 (in hex `0x77`) from `bh` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 119 (in hex `0x77`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x77`. `rip` was `0x555555555184` and is now `0x555555555187`. The instruction is 3 bytes long (`0f b6 f7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 25, line 67: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Show+60>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x77               119                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555189     <main.main_Show+62>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555187` and is now `0x555555555189`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 25, line 68: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Show+62>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518e     <main.main_Show+67>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x8`. `rsi` was `0x77` and is now `0x7fffffffe801`. `rdi` was `0x555555558034` and is now `0x7fffffffe7d0`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 25, line 69: `lea rdi, [Text_Bl]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Show+67>:    lea    rdi,[rip+0x2eaa]        # 0x55555555803f
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555195     <main.main_Show+74>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803f` goes into `rdi`. This is the address of `Text_Bl`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803f`. `rip` was `0x55555555518e` and is now `0x555555555195`. The instruction is 7 bytes long (`48 8d 3d aa 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 25, line 70: `movzx esi, bl`

*load 8 bits*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Show+74>:    movzx  esi,bl
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x88               136                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555198     <main.main_Show+77>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number `0x88` (with a sign that is -120) from `bl` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 136 (in hex `0x88`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x88`. `rip` was `0x555555555195` and is now `0x555555555198`. The instruction is 3 bytes long (`0f b6 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 25, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Show+77>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x88               136                    r13 0x1                1                      fs     0x0                0
  rdi 0x55555555803f     93824992247871         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519a     <main.main_Show+79>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x555555555198` and is now `0x55555555519a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 25, line 72: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519a <main.main_Show+79>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555519f
(gdb) continue
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x8`. `rsi` was `0x88` and is now `0x7fffffffe801`. `rdi` was `0x55555555803f` and is now `0x7fffffffe7d0`. `rip` was `0x55555555519a` and is now `0x55555555519f`. The instruction is 5 bytes long (`e8 91 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 25, line 74: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 25, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551a2     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551a1` and is now `0x5555555551a2`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 25, line 76: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a2 <main.main_Pop_Registers+3>:    ret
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
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0xdd04ed017fa75eb8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x555555558018:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x555555558020:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x555555558028:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x555555558030:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x555555558038:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x555555558040:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x555555558048:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551a2` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `write.asm`: the source code

```nasm
;
; FILE: write.asm
;
; DESCRIPTION:
; Writes to a part of a register and shows the whole.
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
Text_Bl:
  db        "after bl   %016llX", 10, 0                         ; line for the first test
Text_Bx:
  db        "after bx   %016llX", 10, 0                         ; line for the second test
Text_Ebx:
  db        "after ebx  %016llX", 10, 0                         ; line for the third test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes to bl, bx and ebx.
;
; @details Small parts leave the rest alone. A write to ebx clears the upper half.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Byte:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
  mov       bl, 0xFF                                            ; write the lowest byte
  lea       rdi, [Text_Bl]                                      ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Word:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       bx, 0xFFFF                                          ; write the lowest two bytes
  lea       rdi, [Text_Bx]                                      ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Dword:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       ebx, 0xFFFFFFFF                                     ; write the lower half
  lea       rdi, [Text_Ebx]                                     ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Bl:`                                                | A name for the memory that follows. In the code, `Text_Bl` is the address of its first byte, and `[Text_Bl]` is what lies there. |
| 24       | `db "after bl %016llX", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Bx:`                                                | A name for the memory that follows. In the code, `Text_Bx` is the address of its first byte, and `[Text_Bx]` is what lies there. |
| 26       | `db "after bx %016llX", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Ebx:`                                               | A name for the memory that follows. In the code, `Text_Ebx` is the address of its first byte, and `[Text_Ebx]` is what lies there. |
| 28       | `db "after ebx %016llX", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Writes to bl, bx and ebx. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `.main_Byte:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Byte`. |
| 48       | `mov rbx, 0x1122334455667788`                             | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 49       | `mov bl, 0xFF`                                            | It puts the number `0xFF` (255) into `bl`. The old number in `bl` is gone. No flag changes. |
| 50       | `lea rdi, [Text_Bl]`                                      | It works out the address of `Text_Bl` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 52       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 53       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 54       | `.main_Word:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Word`. |
| 55       | `mov rbx, 0x1122334455667788`                             | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 56       | `mov bx, 0xFFFF`                                          | It puts the number `0xFFFF` (65535) into `bx`. The old number in `bx` is gone. No flag changes. |
| 57       | `lea rdi, [Text_Bx]`                                      | It works out the address of `Text_Bx` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 59       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `.main_Dword:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Dword`. |
| 62       | `mov rbx, 0x1122334455667788`                             | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 63       | `mov ebx, 0xFFFFFFFF`                                     | It puts the number `0xFFFFFFFF` (4294967295) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 64       | `lea rdi, [Text_Ebx]`                                     | It works out the address of `Text_Ebx` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 71       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `write` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK017
$ nasm -f elf64 write.asm
$ gcc write.o -o write
$ gdb -q ./write
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 17 write
```

#### Step 1 of 22, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main.main_Byte>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 22, line 48: `mov rbx, 0x1122334455667788`

*fill all 64 bits*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Byte>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x1122334455667788 1234605616436508552    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514b     <main.main_Byte+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0`. That old number is gone now.
- **Registers:**  `rbx` was `0x0` and is now `0x1122334455667788`. `rip` was `0x555555555141` and is now `0x55555555514b`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 22, line 49: `mov bl, 0xFF`

*write the lowest byte*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Byte+10>:    mov    bl,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x11223344556677ff 1234605616436508671    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514d     <main.main_Byte+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number 255 (in hex `0xff`) into `bl`. That fills 1 byte. Before, `bl` held `0x88` (with a sign that is -120). That old number is gone now. `bl` is only 1 byte of `rbx`. The other bytes of `rbx` stay as they were.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x11223344556677ff`. `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`b3 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 22, line 50: `lea rdi, [Text_Bl]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555514d <main.main_Byte+12>:    lea    rdi,[rip+0x2ebc]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x11223344556677ff 1234605616436508671    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Byte+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Bl`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555514d` and is now `0x555555555154`. The instruction is 7 bytes long (`48 8d 3d bc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 22, line 51: `mov rsi, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Byte+19>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x11223344556677ff 1234605616436508671    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x11223344556677ff 1234605616436508671    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Byte+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x11223344556677ff`. Before, `rsi` held `0x7fffffffeae8`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x11223344556677ff`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 22, line 52: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Byte+22>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x11223344556677ff 1234605616436508671    r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x11223344556677ff 1234605616436508671    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555159     <main.main_Byte+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 22, line 53: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Byte+24>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555515e
(gdb) continue
(gdb) info registers
* rax 0x1c               28                   * r9  0x0                0                      cs     0x33               51
  rbx 0x11223344556677ff 1234605616436508671  * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Word>    gs_base 0x0                0
* r8  0x1c               28                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1c`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x11223344556677ff` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x1c`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 22, line 55: `mov rbx, 0x1122334455667788`

*fill all 64 bits again*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Word>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
* rbx 0x1122334455667788 1234605616436508552    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555168     <main.main_Word+10>   gs_base 0x0                0
  r8  0x1c               28                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x11223344556677ff`. That old number is gone now.
- **Registers:**  `rbx` was `0x11223344556677ff` and is now `0x1122334455667788`. `rip` was `0x55555555515e` and is now `0x555555555168`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 22, line 56: `mov bx, 0xFFFF`

*write the lowest two bytes*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Word+10>:    mov    bx,0xffff
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
* rbx 0x112233445566ffff 1234605616436543487    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Word+14>   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number 65535 (in hex `0xffff`) into `bx`. That fills 2 bytes. Before, `bx` held 30600 (in hex `0x7788`). That old number is gone now. `bx` is only 2 bytes of `rbx`. The other bytes of `rbx` stay as they were.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x112233445566ffff`. `rip` was `0x555555555168` and is now `0x55555555516c`. The instruction is 4 bytes long (`66 bb ff ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 22, line 57: `lea rdi, [Text_Bx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Word+14>:    lea    rdi,[rip+0x2eb1]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0x112233445566ffff 1234605616436543487    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Word+21>   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text_Bx`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558024`. `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`48 8d 3d b1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 22, line 58: `mov rsi, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Word+21>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0x112233445566ffff 1234605616436543487    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x112233445566ffff 1234605616436543487    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main.main_Word+24>   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x112233445566ffff`. Before, `rsi` held `0x7fffffffe800`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x112233445566ffff`. `rip` was `0x555555555173` and is now `0x555555555176`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 22, line 59: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Word+24>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x112233445566ffff 1234605616436543487    r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x112233445566ffff 1234605616436543487    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main.main_Word+26>   gs_base 0x0                0
  r8  0x1c               28                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 22, line 60: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Word+26>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555517d
(gdb) continue
(gdb) info registers
* rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0x112233445566ffff 1234605616436543487  * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main.main_Dword>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1c`. `rsi` was `0x112233445566ffff` and is now `0x7fffffffe801`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `r8` was `0x1c` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 22, line 62: `mov rbx, 0x1122334455667788`

*fill all 64 bits again*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Dword>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
* rbx 0x1122334455667788 1234605616436508552    r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555187     <main.main_Dword+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x112233445566ffff`. That old number is gone now.
- **Registers:**  `rbx` was `0x112233445566ffff` and is now `0x1122334455667788`. `rip` was `0x55555555517d` and is now `0x555555555187`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 22, line 63: `mov ebx, 0xFFFFFFFF`

*write the lower half*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Dword+10>:    mov    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
* rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518c     <main.main_Dword+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `ebx`. That fills 4 bytes. Before, `ebx` held `0x55667788`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0xffffffff`. `rip` was `0x555555555187` and is now `0x55555555518c`. The instruction is 5 bytes long (`bb ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 22, line 64: `lea rdi, [Text_Ebx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Dword+15>:    lea    rdi,[rip+0x2ea5]        # 0x555555558038
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558038     93824992247864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555193     <main.main_Dword+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558038` goes into `rdi`. This is the address of `Text_Ebx`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558038`. `rip` was `0x55555555518c` and is now `0x555555555193`. The instruction is 7 bytes long (`48 8d 3d a5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 22, line 65: `mov rsi, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x555555555193 <main.main_Dword+22>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0xffffffff         4294967295             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558038     93824992247864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Dword+25>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0xffffffff`. Before, `rsi` held `0x7fffffffe801`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xffffffff`. `rip` was `0x555555555193` and is now `0x555555555196`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 22, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Dword+25>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0xffffffff         4294967295             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558038     93824992247864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555198     <main.main_Dword+27>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 22, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Dword+27>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x55555555519d
(gdb) continue
(gdb) info registers
* rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1c`. `rsi` was `0xffffffff` and is now `0x7fffffffe801`. `rdi` was `0x555555558038` and is now `0x7fffffffe7d0`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`e8 93 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 22, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xffffffff         4294967295             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x55555555519d` and is now `0x55555555519f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 22, line 70: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551a0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0xffffffff` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555519f` and is now `0x5555555551a0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 22, line 71: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a0 <main.main_Pop_Registers+3>:    ret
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
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x1255666a850696cd
(gdb) x/60xb 0x555555558010
0x555555558010:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x555555558018:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558020:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x555555558028:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x555555558030:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x555555558038:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x555555558040:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x555555558048:    0x6c    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551a0` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [13-registers.pdf](../textbook/steps/13-registers.pdf) shows the steps of the other programs of this chapter, too: `fixed` (4), `gaps` (3), `green` (3), `order` (4), `pair` (4), `trace` (8).

[Back to Week 17](WEEK017.md)
