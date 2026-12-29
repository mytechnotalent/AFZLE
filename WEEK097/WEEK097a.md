# Week 97a: Every Line and Every Step in GDB

This is the second notebook of [Week 97](WEEK097.md), *A Tour of the Real FighterVex: Reading a Large Program*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `order.asm`: the source code

```nasm
;
; FILE: order.asm
;
; DESCRIPTION:
; Solution: tells new packets from old ones, also after 65535.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dw        65533, 65534, 65535, 1, 0, 2                        ; as they arrive
Numbers_End:
Form_New:
  db        "%5d is new", 10, 0                                 ; line for a new packet
Form_Old:
  db        "%5d comes too late", 10, 0                         ; line for an old packet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts out packets that come too late.
;
; @details After 65535 comes 0, because the number has 16 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rbx, [Numbers]                                      ; begin with the first packet
  movzx     r12d, word [rbx]                                    ; load its number
  dec       r12d                                                ; the one before was the last one
.main_Next:
  movzx     r13d, word [rbx]                                    ; load the number of the packet
  mov       eax, r13d                                           ; copy it
  sub       eax, r12d                                           ; how far is it from the newest?
  cmp       ax, 0                                               ; only 16 bits, with a sign
  jle       .main_Late                                          ; branch if it is not newer
  mov       r12d, r13d                                          ; it is the newest one now
  lea       rdi, [Form_New]                                     ; load address of the line
  jmp       .main_Show                                          ; show it
.main_Late:
  lea       rdi, [Form_Old]                                     ; load address of the line
.main_Show:
  mov       esi, r13d                                           ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; write the line
  add       rbx, 2                                              ; go to the next packet
  lea       rax, [Numbers_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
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
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 26       | `dw 65533, 65534, 65535, 1, 0, 2`                         | It writes 6 numbers into memory. `dw` means 2 bytes for each number. |
| 27       | `Numbers_End:`                                            | A name for the memory that follows. In the code, `Numbers_End` is the address of its first byte, and `[Numbers_End]` is what lies there. |
| 28       | `Form_New:`                                               | A name for the memory that follows. In the code, `Form_New` is the address of its first byte, and `[Form_New]` is what lies there. |
| 29       | `db "%5d is new", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Form_Old:`                                               | A name for the memory that follows. In the code, `Form_Old` is the address of its first byte, and `[Form_Old]` is what lies there. |
| 31       | `db "%5d comes too late", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                                   | The function `main` begins here. What it does: Sorts out packets that come too late. |
| 48       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `lea rbx, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `movzx r12d, word [rbx]`                                  | It copies the number in memory at the address in `rbx` (2 bytes) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 54       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 55       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 56       | `movzx r13d, word [rbx]`                                  | It copies the number in memory at the address in `rbx` (2 bytes) into the larger register `r13d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 57       | `mov eax, r13d`                                           | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 58       | `sub eax, r12d`                                           | It subtracts the number in `r12d` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `cmp ax, 0`                                               | It compares the number in `ax` (2 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `jle .main_Late`                                          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Late`. If no, it simply goes on with the next line. |
| 61       | `mov r12d, r13d`                                          | It copies the number in `r13d` into `r12d`. `r13d` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 62       | `lea rdi, [Form_New]`                                     | It works out the address of `Form_New` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `jmp .main_Show`                                          | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 64       | `.main_Late:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Late`. |
| 65       | `lea rdi, [Form_Old]`                                     | It works out the address of `Form_Old` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 67       | `mov esi, r13d`                                           | It copies the number in `r13d` into `esi`. `r13d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `add rbx, 2`                                              | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 71       | `lea rax, [Numbers_End]`                                  | It works out the address of `Numbers_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 73       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 74       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 75       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 77       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 78       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 85       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK097
$ ../engine/build.sh order
Built: order
$ gdb -q ./order
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 97 order
```

#### Step 1 of 99, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
0x7fffffffe8b0:    0x00007fffffffe8e0    0x00007ffff7ab3eff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe888` becomes `0x7fffffffe880`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe880`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 99, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001ffffe9c8
0x7fffffffe8a8:    0x0000555555562bd0    0x00007fffffffe8e0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe880` becomes `0x7fffffffe878`. Then the number `0x7fffffffe9b8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `b8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9b8`.

#### Step 3 of 99, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bd5     <main+5>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe878` becomes `0x7fffffffe870`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe870`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 99, line 52: `lea rbx, [Numbers]`

*begin with the first packet*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <main+5>:    lea    rbx,[rip+0x17f434]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
* rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bdc     <main+12>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rbx`. This is the address of `Numbers`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2010`. `rip` was `0x555555562bd5` and is now `0x555555562bdc`. The instruction is 7 bytes long (`48 8d 1d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 99, line 53: `movzx r12d, word [rbx]`

*load its number*

```text
(gdb) x/i $rip
=> 0x555555562bdc <main+12>:    movzx  r12d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640      * r12 0xfffd             65533                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Numbers`. It takes the small number `0xfffd` (with a sign that is -3) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 65533 (in hex `0xfffd`).
- **Registers:**  `r12` was `0x7fffffffe9b8` and is now `0xfffd`. `rip` was `0x555555562bdc` and is now `0x555555562be0`. The instruction is 4 bytes long (`44 0f b7 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Numbers`): `fd ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffd` (with a sign that is -3).

#### Step 6 of 99, line 54: `dec r12d`

*the one before was the last one*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640      * r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `r12d` held 65533 (in hex `0xfffd`). `dec` subtracts 1, and now it holds 65532 (in hex `0xfffc`).
- **Registers:**  `r12` was `0xfffd` and is now `0xfffc`. `rip` was `0x555555562be0` and is now `0x555555562be3`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624      * r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Numbers`. It takes the small number `0xfffd` (with a sign that is -3) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65533 (in hex `0xfffd`).
- **Registers:**  `r13` was `0x1` and is now `0xfffd`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Numbers`): `fd ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffd` (with a sign that is -3).

#### Step 8 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xfffd             65533                  r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65533 (in hex `0xfffd`). Before, `eax` held `0xf7c19de8`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xfffd`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65533 (in hex `0xfffd`). `r12d` holds 65532 (in hex `0xfffc`). The processor calculates 65533 − 65532 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xfffd` and is now `0x1`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffc             65532                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf3     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 99, line 61: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640      * r12 0xfffd             65533                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf6     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65533 (in hex `0xfffd`). Before, `r12d` held 65532 (in hex `0xfffc`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffc` and is now `0xfffd`. `rip` was `0x555555562bf3` and is now `0x555555562bf6`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 99, line 62: `lea rdi, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Next+19>:    lea    rdi,[rip+0x17f41f]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffd             65533                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
* rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bfd     <main.main_Next+26>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rdi`. This is the address of `Form_New`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e201c`. `rip` was `0x555555562bf6` and is now `0x555555562bfd`. The instruction is 7 bytes long (`48 8d 3d 1f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 99, line 63: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Next+26>:    jmp    0x555555562c06 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffd             65533                  es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0xfffd             65533                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c06`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffd             65533                  es     0x0                0
* rsi 0xfffd             65533                  r13 0xfffd             65533                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 65533 (in hex `0xfffd`). Before, `esi` held `0xffffe9b8` (with a sign that is -5704). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe9b8` and is now `0xfffd`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0xfffd             65533                  es     0x0                0
  rsi 0xfffd             65533                  r13 0xfffd             65533                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
* rsi 0x4                4                      r13 0xfffd             65533                  fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rcx` was `0x5555556e0d58` and is now `0x0`. `rdx` was `0x7fffffffe9c8` and is now `0x0`. `rsi` was `0xfffd` and is now `0x4`. `rdi` was `0x5555556e201c` and is now `0x7fffffffe690`. `r8` was `0x7ffff7c12680` and is now `0xa`. `r9` was `0x7ffff7c13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x7ffff7aa6ee0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffd             65533                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2010`. The processor calculates 0x5555556e2010 + 2 = 0x5555556e2012 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2010` and is now `0x5555556e2012`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffd             65533                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffd             65533                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2012`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e2012 − 0x5555556e201c = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffd             65533                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2012
0x5555556e2012:    0xfe    0xff
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                    * r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2012
0x5555556e2012:    0xfe    0xff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2012`. That is the address: `0x5555556e2012`. That is the place that we call `Numbers+2`. It takes the small number `0xfffe` (with a sign that is -2) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65534 (in hex `0xfffe`).
- **Registers:**  `r13` was `0xfffd` and is now `0xfffe`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2012` (`Numbers+2`): `fe ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffe` (with a sign that is -2).

#### Step 23 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xfffe             65534                  r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65534 (in hex `0xfffe`). Before, `eax` held `0x556e201c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0xfffe`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65534 (in hex `0xfffe`). `r12d` holds 65533 (in hex `0xfffd`). The processor calculates 65534 − 65533 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xfffe` and is now `0x1`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffd             65533                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf3     <main.main_Next+16>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 99, line 61: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0xfffe             65534                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf6     <main.main_Next+19>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65534 (in hex `0xfffe`). Before, `r12d` held 65533 (in hex `0xfffd`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffd` and is now `0xfffe`. `rip` was `0x555555562bf3` and is now `0x555555562bf6`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 99, line 62: `lea rdi, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Next+19>:    lea    rdi,[rip+0x17f41f]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
* rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bfd     <main.main_Next+26>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rdi`. This is the address of `Form_New`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e201c`. `rip` was `0x555555562bf6` and is now `0x555555562bfd`. The instruction is 7 bytes long (`48 8d 3d 1f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 99, line 63: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Next+26>:    jmp    0x555555562c06 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x4                4                      r13 0xfffe             65534                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c06`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
* rsi 0xfffe             65534                  r13 0xfffe             65534                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 65534 (in hex `0xfffe`). Before, `esi` held `4`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x4` and is now `0xfffe`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0xfffe             65534                  r13 0xfffe             65534                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2012     93824993861650       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0xfffe             65534                  fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0xfffe` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e201c` and is now `0x7fffffffe690`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2012`. The processor calculates 0x5555556e2012 + 2 = 0x5555556e2014 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2012` and is now `0x5555556e2014`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2014`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e2014 − 0x5555556e201c = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xfffe             65534                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2014
0x5555556e2014:    0xff    0xff
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2014
0x5555556e2014:    0xff    0xff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2014`. That is the address: `0x5555556e2014`. That is the place that we call `Numbers+4`. It takes the small number `0xffff` (with a sign that is -1) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65535 (in hex `0xffff`).
- **Registers:**  `r13` was `0xfffe` and is now `0xffff`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2014` (`Numbers+4`): `ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xffff` (with a sign that is -1).

#### Step 38 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xffff             65535                  r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65535 (in hex `0xffff`). Before, `eax` held `0x556e201c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0xffff`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65535 (in hex `0xffff`). `r12d` holds 65534 (in hex `0xfffe`). The processor calculates 65535 − 65534 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xffff` and is now `0x1`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xfffe             65534                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf3     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 99, line 61: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf6     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65535 (in hex `0xffff`). Before, `r12d` held 65534 (in hex `0xfffe`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffe` and is now `0xffff`. `rip` was `0x555555562bf3` and is now `0x555555562bf6`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 99, line 62: `lea rdi, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Next+19>:    lea    rdi,[rip+0x17f41f]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
* rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bfd     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rdi`. This is the address of `Form_New`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e201c`. `rip` was `0x555555562bf6` and is now `0x555555562bfd`. The instruction is 7 bytes long (`48 8d 3d 1f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 99, line 63: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Next+26>:    jmp    0x555555562c06 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c06`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
* rsi 0xffff             65535                  r13 0xffff             65535                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 65535 (in hex `0xffff`). Before, `esi` held `0xffffe6c1` (with a sign that is -6463). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe6c1` and is now `0xffff`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0xffff             65535                  r13 0xffff             65535                  fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0xffff` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e201c` and is now `0x7fffffffe690`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2014`. The processor calculates 0x5555556e2014 + 2 = 0x5555556e2016 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2014` and is now `0x5555556e2016`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2016`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e2016 − 0x5555556e201c = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0xffff             65535                  fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2016
0x5555556e2016:    0x01    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2016
0x5555556e2016:    0x01    0x00
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2016`. That is the address: `0x5555556e2016`. That is the place that we call `Numbers+6`. It takes the small number `1` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r13` was `0xffff` and is now `0x1`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2016` (`Numbers+6`): `01 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 53 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `0x556e201c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0x1`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `1`. `r12d` holds 65535 (in hex `0xffff`). The processor calculates 1 − 65535 = -65534 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xffff0002`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xffff             65535                  es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf3     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 99, line 61: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf6     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is `1`. Before, `r12d` held 65535 (in hex `0xffff`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xffff` and is now `0x1`. `rip` was `0x555555562bf3` and is now `0x555555562bf6`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 99, line 62: `lea rdi, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Next+19>:    lea    rdi,[rip+0x17f41f]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bfd     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rdi`. This is the address of `Form_New`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e201c`. `rip` was `0x555555562bf6` and is now `0x555555562bfd`. The instruction is 7 bytes long (`48 8d 3d 1f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 99, line 63: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Next+26>:    jmp    0x555555562c06 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c06`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `1`. Before, `esi` held `0xffffe6c1` (with a sign that is -6463). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe6c1` and is now `0x1`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffff0002` (with a sign that is -65534).
- **Registers:**  `rax` was `0xffff0002` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2016     93824993861654         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x1` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e201c` and is now `0x7fffffffe690`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2016`. The processor calculates 0x5555556e2016 + 2 = 0x5555556e2018 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2016` and is now `0x5555556e2018`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2018`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e2018 − 0x5555556e201c = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e2018
0x5555556e2018:    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e2018
0x5555556e2018:    0x00    0x00
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2018`. That is the address: `0x5555556e2018`. That is the place that we call `Numbers+8`. It takes the small number `0` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2018` (`Numbers+8`): `00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 68 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `0`. Before, `eax` held `0x556e201c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `0`. `r12d` holds `1`. The processor calculates 0 − 1 = -1 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0xffffffff`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `0xffff` (with a sign that is -1), with the number `0`. Secretly it subtracts: -1 − 0 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bff     <main.main_Late>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Late`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 99, line 65: `lea rdi, [Form_Old]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Late>:    lea    rdi,[rip+0x17f422]        # 0x5555556e2028
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
* rdi 0x5555556e2028     93824993861672         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2028` goes into `rdi`. This is the address of `Form_Old`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e2028`. `rip` was `0x555555562bff` and is now `0x555555562c06`. The instruction is 7 bytes long (`48 8d 3d 22 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555556e2028     93824993861672         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `0`. Before, `esi` held `0xffffe6c1` (with a sign that is -6463). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe6c1` and is now `0x0`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x0                0                      r13 0x0                0                      fs     0x0                0
  rdi 0x5555556e2028     93824993861672         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xffffffff` (with a sign that is -1).
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x15               21                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2018     93824993861656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 21 (in hex `0x15`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x15`. `rsi` was `0x0` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e2028` and is now `0x7fffffffe690`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2018`. The processor calculates 0x5555556e2018 + 2 = 0x5555556e201a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2018` and is now `0x5555556e201a`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0x15` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e201a`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e201a − 0x5555556e201c = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x0                0                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be3     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562be3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 99, line 56: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x5555556e201a
0x5555556e201a:    0x02    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be7     <main.main_Next+4>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/2xb 0x5555556e201a
0x5555556e201a:    0x02    0x00
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e201a`. That is the address: `0x5555556e201a`. That is the place that we call `Numbers+10`. It takes the small number `2` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r13` was `0x0` and is now `0x2`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e201a` (`Numbers+10`): `02 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 81 of 99, line 57: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bea     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `2`. Before, `eax` held `0x556e201c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0x2`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 99, line 58: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bed     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `2`. `r12d` holds `1`. The processor calculates 2 − 1 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x1`. `rip` was `0x555555562bea` and is now `0x555555562bed`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 99, line 59: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x555555562bed <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf1     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 99, line 60: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main.main_Next+14>:    jle    0x555555562bff <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf3     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 99, line 61: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf6     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is `2`. Before, `r12d` held `1`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x555555562bf3` and is now `0x555555562bf6`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 99, line 62: `lea rdi, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Next+19>:    lea    rdi,[rip+0x17f41f]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
* rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bfd     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rdi`. This is the address of `Form_New`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e201c`. `rip` was `0x555555562bf6` and is now `0x555555562bfd`. The instruction is 7 bytes long (`48 8d 3d 1f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 99, line 63: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Next+26>:    jmp    0x555555562c06 <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c06     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c06`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 99, line 67: `mov esi, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Show>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c09     <main.main_Show+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is `2`. Before, `esi` held `0xffffe6c1` (with a sign that is -6463). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe6c1` and is now `0x2`. `rip` was `0x555555562c06` and is now `0x555555562c09`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 99, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Show+3>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x2                2                      fs     0x0                0
  rdi 0x5555556e201c     93824993861660         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0b     <main.main_Show+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 99, line 69: `call printf wrt ..plt`

*write the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Show+5>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201a     93824993861658         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c10     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x2` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e201c` and is now `0x7fffffffe690`. `rip` was `0x555555562c0b` and is now `0x555555562c10`. The instruction is 5 bytes long (`e8 70 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 99, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Show+10>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c14     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e201a`. The processor calculates 0x5555556e201a + 2 = 0x5555556e201c and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e201a` and is now `0x5555556e201c`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 99, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Show+14>:    lea    rax,[rip+0x17f401]        # 0x5555556e201c
(gdb) stepi
(gdb) info registers
* rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Show+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x5555556e201c`. `rip` was `0x555555562c14` and is now `0x555555562c1b`. The instruction is 7 bytes long (`48 8d 05 01 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 99, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Show+21>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1e     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e201c`, with `rax`, which holds `0x5555556e201c`. Secretly it subtracts: 0x5555556e201c − 0x5555556e201c = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 99, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Show+24>:    jb     0x555555562be3 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e201c     93824993861660         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c20     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`72 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 99, line 75: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x2                2                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c22     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x556e201c`.
- **Registers:**  `rax` was `0x5555556e201c` and is now `0x0`. `rip` was `0x555555562c20` and is now `0x555555562c22`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 99, line 76: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555562c24     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001ffffe9c8
0x7fffffffe8a8:    0x0000555555562bd0    0x00007fffffffe8e0
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe870` becomes `0x7fffffffe878`.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe878`. `r13` was `0x2` and is now `0x1`. `rip` was `0x555555562c22` and is now `0x555555562c24`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe870`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 97 of 99, line 77: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e201c     93824993861660         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c26     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
0x7fffffffe8b0:    0x00007fffffffe8e0    0x00007ffff7ab3eff
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9b8`. Then `rsp` becomes 8 larger: `0x7fffffffe878` becomes `0x7fffffffe880`.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe880`. `r12` was `0x2` and is now `0x7fffffffe9b8`. `rip` was `0x555555562c24` and is now `0x555555562c26`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe878`. There stood `b8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 98 of 99, line 78: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555562c27     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001ffffe9c8
0x7fffffffe8a8:    0x0000555555562bd0    0x00007fffffffe8e0
0x7fffffffe8b8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe880` becomes `0x7fffffffe888`.
- **Registers:**  `rbx` was `0x5555556e201c` and is now `0x0`. `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x555555562c26` and is now `0x555555562c27`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe880`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 99 of 99, line 79: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
0x7fffffffe8b0:    0x00007fffffffe8e0    0x00007ffff7ab3eff
0x7fffffffe8c0:    0x0000000000000000    0x0b86488709411cab
(gdb) x/44xb 0x5555556e2010
0x5555556e2010:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x5555556e2018:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x5555556e2020:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x5555556e2028:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x5555556e2030:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x5555556e2038:    0x74    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `rip` was `0x555555562c27` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `soft.asm`: the source code

```nasm
;
; FILE: soft.asm
;
; DESCRIPTION:
; Solution: a copy follows the places of the host softly.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Places:
  dd        0.0, 60.0, 60.0, 120.0                              ; what the host says
Places_End:
Part:
  dd        0.5                                                 ; part of the way in each picture
Form:
  db        "host %4.0f   copy %6.2f", 10, 0                    ; one line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Copy:
  resd      1                                                   ; place of the copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a copy to the place that the host sends.
;
; @details The host speaks at every second picture only.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rbx, [Places]                                       ; begin with the first place
.main_Place:
  mov       r12d, 2                                             ; two pictures for each place
.main_Picture:
  movss     xmm0, [rbx]                                         ; load the goal
  subss     xmm0, [Copy]                                        ; way to it
  mulss     xmm0, [Part]                                        ; only a part of it
  addss     xmm0, [Copy]                                        ; from the old place
  movss     [Copy], xmm0                                        ; the copy is there now
  lea       rdi, [Form]                                         ; load address of the line
  cvtss2sd  xmm0, [rbx]                                         ; printf wants 64 bits
  cvtss2sd  xmm1, [Copy]                                        ; printf wants 64 bits
  mov       eax, 2                                              ; numbers with a point
  call      printf wrt ..plt                                    ; show the line
  dec       r12d                                                ; one picture less
  jnz       .main_Picture                                       ; repeat
  add       rbx, 4                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Place                                         ; repeat for all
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
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Places:`                                                 | A name for the memory that follows. In the code, `Places` is the address of its first byte, and `[Places]` is what lies there. |
| 26       | `dd 0.0, 60.0, 60.0, 120.0`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 27       | `Places_End:`                                             | A name for the memory that follows. In the code, `Places_End` is the address of its first byte, and `[Places_End]` is what lies there. |
| 28       | `Part:`                                                   | A name for the memory that follows. In the code, `Part` is the address of its first byte, and `[Part]` is what lies there. |
| 29       | `dd 0.5`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "host %4.0f copy %6.2f", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Copy:`                                                   | A name for the memory that follows. In the code, `Copy` is the address of its first byte, and `[Copy]` is what lies there. |
| 39       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Moves a copy to the place that the host sends. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rbx, [Places]`                                       | It works out the address of `Places` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `.main_Place:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Place`. |
| 62       | `mov r12d, 2`                                             | It puts the number 2 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 63       | `.main_Picture:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Picture`. |
| 64       | `movss xmm0, [rbx]`                                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 65       | `subss xmm0, [Copy]`                                      | It subtracts the number in memory at the place that is called `Copy` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `mulss xmm0, [Part]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Part`. These are floats. The result stays in `xmm0`. No flag changes. |
| 67       | `addss xmm0, [Copy]`                                      | It adds the number in memory at the place that is called `Copy` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 68       | `movss [Copy], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Copy`. No flag changes. |
| 69       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `cvtss2sd xmm0, [rbx]`                                    | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm0`. No flag changes. |
| 71       | `cvtss2sd xmm1, [Copy]`                                   | It makes a double from the float: it takes the number in memory at the place that is called `Copy` and puts the result into `xmm1`. No flag changes. |
| 72       | `mov eax, 2`                                              | It puts the number 2 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 73       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 75       | `jnz .main_Picture`                                       | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Picture`. If no, it simply goes on with the next line. |
| 76       | `add rbx, 4`                                              | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 77       | `lea rax, [Places_End]`                                   | It works out the address of `Places_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 79       | `jb .main_Place`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Place`. If no, it simply goes on with the next line. |
| 80       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 91       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `soft` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK097
$ ../engine/build.sh soft
Built: soft
$ gdb -q ./soft
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 97 soft
```

#### Step 1 of 125, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
0x7fffffffe8b0:    0x00007fffffffe8e0    0x00007ffff7ab3eff
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe888` becomes `0x7fffffffe880`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe880`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 125, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe878     0x7fffffffe878       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe878:    0x00007fffffffe9b8    0x0000000000000000
0x7fffffffe888:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe898:    0x00007fffffffe9b8    0x00000001ffffe9c8
0x7fffffffe8a8:    0x0000555555562bd0    0x00007fffffffe8e0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe880` becomes `0x7fffffffe878`. Then the number `0x7fffffffe9b8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe878`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe878`, holds `b8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9b8`.

#### Step 3 of 125, line 59: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe878`. The processor calculates 0x7fffffffe878 − 8 = 0x7fffffffe870 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 125, line 60: `lea rbx, [Places]`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rbx,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
* rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x7fffffffe9b8     140737488349624        es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bde     <main.main_Place>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rbx`. This is the address of `Places`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 1d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 125, line 62: `mov r12d, 2`

*two pictures for each place*

```text
(gdb) x/i $rip
=> 0x555555562bde <main.main_Place>:    mov    r12d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640      * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be4     <main.main_Picture>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe9b8` (with a sign that is -5704). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9b8` and is now `0x2`. `rip` was `0x555555562bde` and is now `0x555555562be4`. The instruction is 6 bytes long (`41 bc 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 125, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be8`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 7 of 125, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x1843e4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf0     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 0 − 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bf0`. The instruction is 8 bytes long (`f3 0f 5c 05 e4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 8 of 125, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x17f428]        # 0x5555556e2020
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2020`. That is the place that we call `Part`. It calculates with the lowest float of each register: 0 × 0.5 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf8`. The instruction is 8 bytes long (`f3 0f 59 05 28 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2020` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 9 of 125, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x1843d4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c00     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 0 + 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf8` and is now `0x555555562c00`. The instruction is 8 bytes long (`f3 0f 58 05 d4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 10 of 125, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x1843cc],xmm0        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c08     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 0.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c08`. The instruction is 8 bytes long (`f3 0f 11 05 cc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd4`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 125, line 69: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Picture+36>:    lea    rdi,[rip+0x17f415]        # 0x5555556e2024
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0f     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2024` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2024`. `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`48 8d 3d 15 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 125, line 70: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Picture+43>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c13     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c13`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 13 of 125, line 71: `cvtss2sd xmm1, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Picture+47>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843b9]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c1b`. The instruction is 8 bytes long (`f3 0f 5a 0d b9 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 14 of 125, line 72: `mov eax, 2`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Picture+55>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9c8     140737488349640        r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe9b8     140737488349624        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c20     <main.main_Picture+…   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7c19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x2`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 125, line 73: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Picture+60>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c25     <main.main_Picture+…   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6f68, 0x7473, 0x2020, 0x2020, 0x2030, 0x2020, 0x6f63, 0x7970}, v8_half = {0x6f68, 0x7473, 0x2020, 0x2020, 0x2030, 0x2020, 0x6f63, 0x7970}, v4_float = {0x74736f68, 0x20202020, 0x20202030, 0x79706f63}, v2_double = {0x2020202074736f68, 0x79706f6320202030}, v16_int8 = {0x68, 0x6f, 0x73, 0x74, 0x20, 0x20, 0x20, 0x20, 0x30, 0x20, 0x20, 0x20, 0x63, 0x6f, 0x70, 0x79}, v8_int16 = {0x6f68, 0x7473, 0x2020, 0x2020, 0x2030, 0x2020, 0x6f63, 0x7970}, v4_int32 = {0x74736f68, 0x20202020, 0x20202030, 0x79706f63}, v2_int64 = {0x2020202074736f68, 0x79706f6320202030}, uint128 = 0x79706f63202020302020202074736f68}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2030, 0x2020, 0x6f63, 0x7970, 0x2020, 0x3020, 0x302e, 0xa30}, v8_half = {0x2030, 0x2020, 0x6f63, 0x7970, 0x2020, 0x3020, 0x302e, 0xa30}, v4_float = {0x20202030, 0x79706f63, 0x30202020, 0xa30302e}, v2_double = {0x79706f6320202030, 0xa30302e30202020}, v16_int8 = {0x30, 0x20, 0x20, 0x20, 0x63, 0x6f, 0x70, 0x79, 0x20, 0x20, 0x20, 0x30, 0x2e, 0x30, 0x30, 0xa}, v8_int16 = {0x2030, 0x2020, 0x6f63, 0x7970, 0x2020, 0x3020, 0x302e, 0xa30}, v4_int32 = {0x20202030, 0x79706f63, 0x30202020, 0xa30302e}, v2_int64 = {0x79706f6320202030, 0xa30302e30202020}, uint128 = 0xa30302e3020202079706f6320202030}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff00, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffff00, 0xff0000ff, 0x0, 0x0}, v2_double = {0xff0000ffffffff00, 0x0}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xff00, 0xffff, 0xff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffff00, 0xff0000ff, 0x0, 0x0}, v2_int64 = {0xff0000ffffffff00, 0x0}, uint128 = 0xff0000ffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff00, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffff00, 0xff00ffff, 0x0, 0x0}, v2_double = {0xff00ffffffffff00, 0x0}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xff00, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffff00, 0xff00ffff, 0x0, 0x0}, v2_int64 = {0xff00ffffffffff00, 0x0}, uint128 = 0xff00ffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rcx` was `0x5555556e0d58` and is now `0x0`. `rdx` was `0x7fffffffe9c8` and is now `0x0`. `rsi` was `0x7fffffffe9b8` and is now `0x7fffffffe6c0`. `rdi` was `0x5555556e2024` and is now `0x7fffffffe690`. `r8` was `0x7ffff7c12680` and is now `0x18`. `r9` was `0x7ffff7c13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x7ffff7aa6ee0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 125, line 74: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Picture+65>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c28     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555562c25` and is now `0x555555562c28`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 125, line 75: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Picture+68>:    jne    0x555555562be4 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be4     <main.main_Picture>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Picture`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562be4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 125, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be8`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 19 of 125, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x1843e4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf0     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 0 − 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bf0`. The instruction is 8 bytes long (`f3 0f 5c 05 e4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 20 of 125, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x17f428]        # 0x5555556e2020
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2020`. That is the place that we call `Part`. It calculates with the lowest float of each register: 0 × 0.5 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf8`. The instruction is 8 bytes long (`f3 0f 59 05 28 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2020` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 21 of 125, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x1843d4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c00     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 0 + 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf8` and is now `0x555555562c00`. The instruction is 8 bytes long (`f3 0f 58 05 d4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 22 of 125, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x1843cc],xmm0        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c08     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 0.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c08`. The instruction is 8 bytes long (`f3 0f 11 05 cc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e6fd4`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 23 of 125, line 69: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Picture+36>:    lea    rdi,[rip+0x17f415]        # 0x5555556e2024
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0f     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2024` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e2024`. `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`48 8d 3d 15 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 125, line 70: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Picture+43>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c13     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2010`. That is the address: `0x5555556e2010`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c13`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2010` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 25 of 125, line 71: `cvtss2sd xmm1, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Picture+47>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843b9]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x2020, 0x3020, 0x302e, 0xa30}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x2020, 0x3020, 0x302e, 0xa30}, v4_float = {0x0, 0x0, 0x30202020, 0xa30302e}, v2_double = {0x0, 0xa30302e30202020}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x20, 0x20, 0x30, 0x2e, 0x30, 0x30, 0xa}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x2020, 0x3020, 0x302e, 0xa30}, v4_int32 = {0x0, 0x0, 0x30202020, 0xa30302e}, v2_int64 = {0x0, 0xa30302e30202020}, uint128 = 0xa30302e302020200000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c1b`. The instruction is 8 bytes long (`f3 0f 5a 0d b9 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 26 of 125, line 72: `mov eax, 2`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Picture+55>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c0     140737488348864        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c20     <main.main_Picture+…   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held 24 (in hex `0x18`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x18` and is now `0x2`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 125, line 73: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Picture+60>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c25     <main.main_Picture+…   gs_base 0x0                0
* r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rsi` was `0x7fffffffe6c0` and is now `0x7fffffffe6c1`. `rdi` was `0x5555556e2024` and is now `0x7fffffffe690`. `r8` was `0x18` and is now `0x30`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 125, line 74: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Picture+65>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c28     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555562c25` and is now `0x555555562c28`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 125, line 75: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Picture+68>:    jne    0x555555562be4 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2010     93824993861648         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c2a     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562c2a`. The instruction is 2 bytes long (`75 ba`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 125, line 76: `add rbx, 4`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Picture+70>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c2e     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e2010`. The processor calculates 0x5555556e2010 + 4 = 0x5555556e2014 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2010` and is now `0x5555556e2014`. `rip` was `0x555555562c2a` and is now `0x555555562c2e`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 125, line 77: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main.main_Picture+74>:    lea    rax,[rip+0x17f3eb]        # 0x5555556e2020
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c35     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2020` goes into `rax`. This is the address of `Part`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2020`. `rip` was `0x555555562c2e` and is now `0x555555562c35`. The instruction is 7 bytes long (`48 8d 05 eb f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 125, line 78: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Picture+81>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c38     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2014`, with `rax`, which holds `0x5555556e2020`. Secretly it subtracts: 0x5555556e2014 − 0x5555556e2020 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c38`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 125, line 79: `jb .main_Place`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Picture+84>:    jb     0x555555562bde <main.main_Place>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bde     <main.main_Place>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Place`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562bde`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 125, line 62: `mov r12d, 2`

*two pictures for each place*

```text
(gdb) x/i $rip
=> 0x555555562bde <main.main_Place>:    mov    r12d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be4     <main.main_Picture>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `r12d`. That fills 4 bytes. Before, `r12d` held `0`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0x2`. `rip` was `0x555555562bde` and is now `0x555555562be4`. The instruction is 6 bytes long (`41 bc 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 125, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2014`. That is the address: `0x5555556e2014`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be8`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2014` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 36 of 125, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x1843e4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf0     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 60 − 0 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bf0`. The instruction is 8 bytes long (`f3 0f 5c 05 e4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 125, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x17f428]        # 0x5555556e2020
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2020`. That is the place that we call `Part`. It calculates with the lowest float of each register: 60 × 0.5 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf8`. The instruction is 8 bytes long (`f3 0f 59 05 28 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2020` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 38 of 125, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x1843d4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c00     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 30 + 0 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf8` and is now `0x555555562c00`. The instruction is 8 bytes long (`f3 0f 58 05 d4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 39 of 125, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x1843cc],xmm0        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c08     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 30.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c08`. The instruction is 8 bytes long (`f3 0f 11 05 cc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 00 00` and are now `00 00 f0 41`. The lowest byte stands first. As a float that is 30.

#### Step 40 of 125, line 69: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Picture+36>:    lea    rdi,[rip+0x17f415]        # 0x5555556e2024
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0f     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2024` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e2024`. `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`48 8d 3d 15 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 125, line 70: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Picture+43>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c13     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2014`. That is the address: `0x5555556e2014`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c13`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2014` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 42 of 125, line 71: `cvtss2sd xmm1, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Picture+47>:    cvtss2sd xmm1,DWORD PTR [rip+0x1843b9]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2020     93824993861664         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c1b     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It makes a double (8 bytes) from the float 30. The result is 30. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c1b`. The instruction is 8 bytes long (`f3 0f 5a 0d b9 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 43 of 125, line 72: `mov eax, 2`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Picture+55>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c20     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held `0x556e2020`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x5555556e2020` and is now `0x2`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 125, line 73: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Picture+60>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c25     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x18`. `rdi` was `0x5555556e2024` and is now `0x7fffffffe690`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x1`. `r11` was `0x0` and is now `0x1`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 125, line 74: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Picture+65>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c28     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555562c25` and is now `0x555555562c28`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 125, line 75: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Picture+68>:    jne    0x555555562be4 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be4     <main.main_Picture>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Picture`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c28` and is now `0x555555562be4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 125, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562be8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2014`. That is the address: `0x5555556e2014`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be8`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2014` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 48 of 125, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x555555562be8 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x1843e4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf0     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 60 − 30 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be8` and is now `0x555555562bf0`. The instruction is 8 bytes long (`f3 0f 5c 05 e4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 49 of 125, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x17f428]        # 0x5555556e2020
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bf8     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2020
0x5555556e2020:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2020`. That is the place that we call `Part`. It calculates with the lowest float of each register: 30 × 0.5 = 15. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf0` and is now `0x555555562bf8`. The instruction is 8 bytes long (`f3 0f 59 05 28 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2020` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 50 of 125, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x1843d4]        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c00     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It calculates with the lowest float of each register: 15 + 30 = 45. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf8` and is now `0x555555562c00`. The instruction is 8 bytes long (`f3 0f 58 05 d4 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e6fd4`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 51 of 125, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x1843cc],xmm0        # 0x5555556e6fd4
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe690     140737488348816        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c08     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e6fd4
0x5555556e6fd4:    0x00    0x00    0x34    0x42
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e6fd4`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 45.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c08`. The instruction is 8 bytes long (`f3 0f 11 05 cc 43 18 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e6fd4` were `00 00 f0 41` and are now `00 00 34 42`. The lowest byte stands first. As a float that is 45.

#### Step 52 of 125, line 69: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Picture+36>:    lea    rdi,[rip+0x17f415]        # 0x5555556e2024
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c0f     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2024` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe690` and is now `0x5555556e2024`. `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`48 8d 3d 15 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 125, line 70: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Picture+43>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2014     93824993861652         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6c1     140737488348865        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2024     93824993861668         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe930     0x7fffffffe930         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562c13     <main.main_Picture+…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007fffffffe9b8
0x7fffffffe880:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe890:    0x0000000000000001    0x00007fffffffe9b8
0x7fffffffe8a0:    0x00000001ffffe9c8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2014
0x5555556e2014:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x5555556e2010
0x5555556e2010:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x5555556e2018:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x5555556e2020:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x5555556e2028:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x5555556e2030:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x5555556e2038:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2014`. That is the address: `0x5555556e2014`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c13`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2014` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

**This page shows the steps 1 to 53 of the 125 steps of `soft`.** You find all of them in the extra book [68-tour.pdf](../textbook/steps/68-tour.pdf).

---

## More Programs

The extra book [68-tour.pdf](../textbook/steps/68-tour.pdf) shows the steps of the other programs of this chapter, too: `broken` (83), `cells` (61), `fixed` (99).

[Back to Week 97](WEEK097.md)
