# Week 4a: Every Line and Every Step in GDB

This is the second notebook of [Week 4](WEEK004.md), *Hex: Binary for People and Reading a Memory Dump*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `hex.asm`: the source code

```nasm
;
; FILE: hex.asm
;
; DESCRIPTION:
; Shows a byte as two hex digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Digits:
  db        "0123456789ABCDEF"                                  ; the sixteen digits
Text:
  db        "%d is %c%c", 10, 0                                 ; line for number and digits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a number in hex.
;
; @details The upper four bits choose the first digit, and the lower four bits the second one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rax, [Digits]                                       ; load address of the digits
  mov       r10d, NUMBER                                        ; load the number
  shr       r10d, 4                                             ; keep the upper four bits
  movzx     edx, byte [rax+r10]                                 ; load the first digit
  mov       r10d, NUMBER                                        ; load the number again
  and       r10d, 15                                            ; keep the lower four bits
  movzx     ecx, byte [rax+r10]                                 ; load the second digit
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, NUMBER                                         ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show everything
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
| 18       | `NUMBER equ 42`                                           | It gives a number a name: `NUMBER` means `42` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Digits:`                                                 | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 26       | `db "0123456789ABCDEF"`                                   | It writes text into memory. `db` means 1 byte for each letter. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%d is %c%c", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Shows a number in hex. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `lea rax, [Digits]`                                       | It works out the address of `Digits` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 48       | `mov r10d, NUMBER`                                        | It puts the number `NUMBER` (that is 42) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 49       | `shr r10d, 4`                                             | It moves all bits of `r10d` 4 places to the right. Zeros come in at the left. That is the same as dividing by 16, and the rest is lost. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 50       | `movzx edx, byte [rax+r10]`                               | It copies the number in memory at the address in `rax` plus `r10` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 51       | `mov r10d, NUMBER`                                        | It puts the number `NUMBER` (that is 42) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 52       | `and r10d, 15`                                            | It keeps the bits of `r10d` where the number 15 also has a 1, and sets all others to 0. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 53       | `movzx ecx, byte [rax+r10]`                               | It copies the number in memory at the address in `rax` plus `r10` (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 54       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov esi, NUMBER`                                         | It puts the number `NUMBER` (that is 42) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 56       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 57       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 58       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 59       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 61       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `hex` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK004
$ nasm -f elf64 hex.asm
$ gcc hex.o -o hex
$ gdb -q ./hex
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 4 hex
```

#### Step 1 of 15, line 46: `sub rsp, 8`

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
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 15, line 47: `lea rax, [Digits]`

*load address of the digits*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    lea    rax,[rip+0x2ec5]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Digits`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558010`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 05 c5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 15, line 48: `mov r10d, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555514b <main+11>:    mov    r10d,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2a               42                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555151     <main+17>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x2a`. `rip` was `0x55555555514b` and is now `0x555555555151`. The instruction is 6 bytes long (`41 ba 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 15, line 49: `shr r10d, 4`

*keep the upper four bits*

```text
(gdb) x/i $rip
=> 0x555555555151 <main+17>:    shr    r10d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555155     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It moves all bits of `r10d` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0010 1010 before = 420000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `r10` was `0x2a` and is now `0x2`. `rip` was `0x555555555151` and is now `0x555555555155`. The instruction is 4 bytes long (`41 c1 ea 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 15, line 50: `movzx edx, byte [rax+r10]`

*load the first digit*

```text
(gdb) x/i $rip
=> 0x555555555155 <main+21>:    movzx  edx,BYTE PTR [rax+r10*1]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x32
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515a     <main+26>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558012
0x555555558012:    0x32
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `r10` holds `2`. It calculates `rax+r10` and gets `0x555555558012`. That is the place that we call `Digits+2`. It takes the small number 50 (in hex `0x32`) from the memory at `[rax+r10]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 50 (in hex `0x32`).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x32`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`42 0f b6 14 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Digits+2`): `32`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 15, line 51: `mov r10d, NUMBER`

*load the number again*

```text
(gdb) x/i $rip
=> 0x55555555515a <main+26>:    mov    r10d,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2a               42                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main+32>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `r10d`. That fills 4 bytes. Before, `r10d` held `2`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x2` and is now `0x2a`. `rip` was `0x55555555515a` and is now `0x555555555160`. The instruction is 6 bytes long (`41 ba 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 15, line 52: `and r10d, 15`

*keep the lower four bits*

```text
(gdb) x/i $rip
=> 0x555555555160 <main+32>:    and    r10d,0xf
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555164     <main+36>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0010 1010 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 1010 result = 10`
- **Registers:**  `r10` was `0x2a` and is now `0xa`. `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`41 83 e2 0f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 15, line 53: `movzx ecx, byte [rax+r10]`

*load the second digit*

```text
(gdb) x/i $rip
=> 0x555555555164 <main+36>:    movzx  ecx,BYTE PTR [rax+r10*1]
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0x41
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
* rcx 0x41               65                     r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main+41>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0x41
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `r10` holds 10 (in hex `0xa`). It calculates `rax+r10` and gets `0x55555555801a`. That is the place that we call `Digits+10`. It takes the small number 65 (in hex `0x41`) from the memory at `[rax+r10]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is 65 (in hex `0x41`).
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x41`. `rip` was `0x555555555164` and is now `0x555555555169`. The instruction is 5 bytes long (`42 0f b6 0c 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801a` (`Digits+10`): `41`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 15, line 54: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555169 <main+41>:    lea    rdi,[rip+0x2eb0]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x41               65                     r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555170     <main+48>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558020`. `rip` was `0x555555555169` and is now `0x555555555170`. The instruction is 7 bytes long (`48 8d 3d b0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 15, line 55: `mov esi, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555170 <main+48>:    mov    esi,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x41               65                     r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555175     <main+53>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x2a`. `rip` was `0x555555555170` and is now `0x555555555175`. The instruction is 5 bytes long (`be 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 15, line 56: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555175 <main+53>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x41               65                     r11 0x203              515                    ds     0x0                0
  rdx 0x32               50                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2a               42                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555177     <main+55>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 15, line 57: `call printf wrt ..plt`

*show everything*

```text
(gdb) x/i $rip
=> 0x555555555177 <main+55>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517c
(gdb) continue
(gdb) info registers
* rax 0x9                9                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rcx` was `0x41` and is now `0x0`. `rdx` was `0x32` and is now `0x0`. `rsi` was `0x2a` and is now `0x0`. `rdi` was `0x555555558020` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0xa` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555177` and is now `0x55555555517c`. The instruction is 5 bytes long (`e8 b4 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 15, line 59: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 15, line 60: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555182     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555517e` and is now `0x555555555182`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 15, line 61: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xeddd1968e396b832
(gdb) x/28xb 0x555555558010
0x555555558010:    0x30    0x31    0x32    0x33    0x34    0x35    0x36    0x37
0x555555558018:    0x38    0x39    0x41    0x42    0x43    0x44    0x45    0x46
0x555555558020:    0x25    0x64    0x20    0x69    0x73    0x20    0x25    0x63
0x555555558028:    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555182` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 4](WEEK004.md)
