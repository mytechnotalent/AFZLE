# Week 59a: Every Line and Every Step in GDB

This is the second notebook of [Week 59](WEEK059.md), *Floating-Point Numbers: Sign, Exponent and Fraction*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `divide.asm`: the source code

```nasm
;
; FILE: divide.asm
;
; DESCRIPTION:
; Calculates with numbers that have a point.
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
Width:
  dd        7.5                                                 ; width of a room
Height:
  dd        2.0                                                 ; height of a room
Text:
  db        "%.2f times %.2f is %.2f", 10, 0                    ; first line
Text_Root:
  db        "the root of %.2f is %.4f", 10, 0                   ; second line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Area:
  resd      1                                                   ; the product
Root:
  resd      1                                                   ; the square root

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies and calculates a square root.
;
; @details printf only takes numbers with 64 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
  cvtss2sd  xmm0, [Width]                                       ; load the width
  cvtss2sd  xmm1, [Height]                                      ; load the height
  cvtss2sd  xmm2, [Area]                                        ; load the product
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 3                                              ; 3 numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm0, [Area]                                        ; load the product
  cvtss2sd  xmm1, [Root]                                        ; load the root
  lea       rdi, [Text_Root]                                    ; load address of the line
  mov       eax, 2                                              ; 2 numbers with a point follow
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
| 23       | `Width:`                                                  | A name for the memory that follows. In the code, `Width` is the address of its first byte, and `[Width]` is what lies there. |
| 24       | `dd 7.5`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Height:`                                                 | A name for the memory that follows. In the code, `Height` is the address of its first byte, and `[Height]` is what lies there. |
| 26       | `dd 2.0`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%.2f times %.2f is %.2f", 10, 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Root:`                                              | A name for the memory that follows. In the code, `Text_Root` is the address of its first byte, and `[Text_Root]` is what lies there. |
| 30       | `db "the root of %.2f is %.4f", 10, 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `Area:`                                                   | A name for the memory that follows. In the code, `Area` is the address of its first byte, and `[Area]` is what lies there. |
| 38       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 39       | `Root:`                                                   | A name for the memory that follows. In the code, `Root` is the address of its first byte, and `[Root]` is what lies there. |
| 40       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 46       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 56       | `main:`                                                   | The function `main` begins here. What it does: Multiplies and calculates a square root. |
| 57       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 58       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `movss xmm0, [Width]`                                     | It reads a float (4 bytes) from the memory at the place that is called `Width` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 60       | `mulss xmm0, [Height]`                                    | It multiplies `xmm0` by the number in memory at the place that is called `Height`. These are floats. The result stays in `xmm0`. No flag changes. |
| 61       | `movss [Area], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Area`. No flag changes. |
| 62       | `cvtss2sd xmm0, [Width]`                                  | It makes a double from the float: it takes the number in memory at the place that is called `Width` and puts the result into `xmm0`. No flag changes. |
| 63       | `cvtss2sd xmm1, [Height]`                                 | It makes a double from the float: it takes the number in memory at the place that is called `Height` and puts the result into `xmm1`. No flag changes. |
| 64       | `cvtss2sd xmm2, [Area]`                                   | It makes a double from the float: it takes the number in memory at the place that is called `Area` and puts the result into `xmm2`. No flag changes. |
| 65       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov eax, 3`                                              | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `sqrtss xmm0, [Area]`                                     | It calculates the square root of the number in memory at the place that is called `Area` and puts it into `xmm0`. No flag changes. |
| 69       | `movss [Root], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Root`. No flag changes. |
| 70       | `cvtss2sd xmm0, [Area]`                                   | It makes a double from the float: it takes the number in memory at the place that is called `Area` and puts the result into `xmm0`. No flag changes. |
| 71       | `cvtss2sd xmm1, [Root]`                                   | It makes a double from the float: it takes the number in memory at the place that is called `Root` and puts the result into `xmm1`. No flag changes. |
| 72       | `lea rdi, [Text_Root]`                                    | It works out the address of `Text_Root` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `mov eax, 2`                                              | It puts the number 2 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 74       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 76       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 84       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `divide` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK059
$ nasm -f elf64 divide.asm
$ gcc divide.o -o divide
$ gdb -q ./divide
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 59 divide
```

#### Step 1 of 20, line 58: `sub rsp, 8`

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
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 20, line 59: `movss xmm0, [Width]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    movss  xmm0,DWORD PTR [rip+0x2ec4]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40f00000, 0x0, 0x0, 0x0}, v2_double = {0x40f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40f00000, 0x0}, uint128 = 0x40f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Width`. It copies one float, 4 bytes, from the memory at `[Width]` into `xmm0`. The number is 7.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555514c`. The instruction is 8 bytes long (`f3 0f 10 05 c4 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Width`): `00 00 f0 40`. The lowest byte stands first. Reading does not change them. As a float that is 7.5.

#### Step 3 of 20, line 60: `mulss xmm0, [Height]`

*multiply by the second one*

```text
(gdb) x/i $rip
=> 0x55555555514c <main+12>:    mulss  xmm0,DWORD PTR [rip+0x2ec0]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main+20>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Height`. It calculates with the lowest float of each register: 7.5 × 2 = 15. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 59 05 c0 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Height`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 4 of 20, line 61: `movss [Area], xmm0`

*keep the product*

```text
(gdb) x/i $rip
=> 0x555555555154 <main+20>:    movss  DWORD PTR [rip+0x2ef4],xmm0        # 0x555555558050
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main+28>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_Root+31`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Area]`. The number is 15.
- **Registers:**  `rip` was `0x555555555154` and is now `0x55555555515c`. The instruction is 8 bytes long (`f3 0f 11 05 f4 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Text_Root+31`) were `00 00 00 00` and are now `00 00 70 41`. The lowest byte stands first. As a float that is 15.

#### Step 5 of 20, line 62: `cvtss2sd xmm0, [Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x55555555515c <main+28>:    cvtss2sd xmm0,DWORD PTR [rip+0x2eac]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555164     <main+36>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x401e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x401e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x401e0000, 0x0, 0x0}, v2_double = {0x401e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x1e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x401e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x401e0000, 0x0, 0x0}, v2_int64 = {0x401e000000000000, 0x0}, uint128 = 0x401e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Width`. It makes a double (8 bytes) from the float 7.5. The result is 7.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555515c` and is now `0x555555555164`. The instruction is 8 bytes long (`f3 0f 5a 05 ac 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Width`): `00 00 f0 40`. The lowest byte stands first. Reading does not change them. As a float that is 7.5.

#### Step 6 of 20, line 63: `cvtss2sd xmm1, [Height]`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555555164 <main+36>:    cvtss2sd xmm1,DWORD PTR [rip+0x2ea8]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516c     <main+44>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40000000, 0x0, 0x0}, v2_double = {0x4000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40000000, 0x0, 0x0}, v2_int64 = {0x4000000000000000, 0x0}, uint128 = 0x4000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Height`. It makes a double (8 bytes) from the float 2. The result is 2. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555555164` and is now `0x55555555516c`. The instruction is 8 bytes long (`f3 0f 5a 0d a8 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Height`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 7 of 20, line 64: `cvtss2sd xmm2, [Area]`

*load the product*

```text
(gdb) x/i $rip
=> 0x55555555516c <main+44>:    cvtss2sd xmm2,DWORD PTR [rip+0x2edc]        # 0x555555558050
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main+52>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x5f5f, 0x696c, 0x6362, 0x655f}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x5f5f, 0x696c, 0x6362, 0x655f}, v4_float = {0x0, 0x402e0000, 0x696c5f5f, 0x655f6362}, v2_double = {0x402e000000000000, 0x655f6362696c5f5f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x5f, 0x5f, 0x6c, 0x69, 0x62, 0x63, 0x5f, 0x65}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x5f5f, 0x696c, 0x6362, 0x655f}, v4_int32 = {0x0, 0x402e0000, 0x696c5f5f, 0x655f6362}, v2_int64 = {0x402e000000000000, 0x655f6362696c5f5f}, uint128 = 0x655f6362696c5f5f402e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_Root+31`. It makes a double (8 bytes) from the float 15. The result is 15. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555174`. The instruction is 8 bytes long (`f3 0f 5a 15 dc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_Root+31`): `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 8 of 20, line 65: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main+52>:    lea    rdi,[rip+0x2e9d]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main+59>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`48 8d 3d 9d 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 20, line 66: `mov eax, 3`

*3 numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517b <main+59>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main+64>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x3`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 20, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main+64>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main+69>           gs_base 0x0                0
* r8  0x19               25                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2e37, 0x3035, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v8_half = {0x2e37, 0x3035, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_float = {0x30352e37, 0x6d697420, 0x32207365, 0x2030302e}, v2_double = {0x6d69742030352e37, 0x2030302e32207365}, v16_int8 = {0x37, 0x2e, 0x35, 0x30, 0x20, 0x74, 0x69, 0x6d, 0x65, 0x73, 0x20, 0x32, 0x2e, 0x30, 0x30, 0x20}, v8_int16 = {0x2e37, 0x3035, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_int32 = {0x30352e37, 0x6d697420, 0x32207365, 0x2030302e}, v2_int64 = {0x6d69742030352e37, 0x2030302e32207365}, uint128 = 0x2030302e322073656d69742030352e37}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2073, 0x2e32, 0x3030, 0x6920, 0x2073, 0x3531, 0x302e, 0xa30}, v8_half = {0x2073, 0x2e32, 0x3030, 0x6920, 0x2073, 0x3531, 0x302e, 0xa30}, v4_float = {0x2e322073, 0x69203030, 0x35312073, 0xa30302e}, v2_double = {0x692030302e322073, 0xa30302e35312073}, v16_int8 = {0x73, 0x20, 0x32, 0x2e, 0x30, 0x30, 0x20, 0x69, 0x73, 0x20, 0x31, 0x35, 0x2e, 0x30, 0x30, 0xa}, v8_int16 = {0x2073, 0x2e32, 0x3030, 0x6920, 0x2073, 0x3531, 0x302e, 0xa30}, v4_int32 = {0x2e322073, 0x69203030, 0x35312073, 0xa30302e}, v2_int64 = {0x692030302e322073, 0xa30302e35312073}, uint128 = 0xa30302e35312073692030302e322073}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff00, 0x0, 0x0, 0x0}, v2_double = {0xff00, 0x0}, v16_int8 = {0x0, 0xff, 0x0 <repeats 14 times>}, v8_int16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff00, 0x0, 0x0, 0x0}, v2_int64 = {0xff00, 0x0}, uint128 = 0xff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v8_half = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v4_float = {0xff00, 0x0, 0x0, 0xff0000}, v2_double = {0xff00, 0xff000000000000}, v16_int8 = {0x0, 0xff, 0x0 <repeats 12 times>, 0xff, 0x0}, v8_int16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v4_int32 = {0xff00, 0x0, 0x0, 0xff0000}, v2_int64 = {0xff00, 0xff000000000000}, uint128 = 0xff000000000000000000000000ff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x19`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x7fffffffe810`. `rdi` was `0x555555558018` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x19`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 ab fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 20, line 68: `sqrtss xmm0, [Area]`

*calculate the square root*

```text
(gdb) x/i $rip
=> 0x555555555185 <main+69>:    sqrtss xmm0,DWORD PTR [rip+0x2ec3]        # 0x555555558050
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518d     <main+77>           gs_base 0x0                0
  r8  0x19               25                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v8_half = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_float = {0x4077def6, 0x6d697420, 0x32207365, 0x2030302e}, v2_double = {0x6d6974204077def6, 0x2030302e32207365}, v16_int8 = {0xf6, 0xde, 0x77, 0x40, 0x20, 0x74, 0x69, 0x6d, 0x65, 0x73, 0x20, 0x32, 0x2e, 0x30, 0x30, 0x20}, v8_int16 = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_int32 = {0x4077def6, 0x6d697420, 0x32207365, 0x2030302e}, v2_int64 = {0x6d6974204077def6, 0x2030302e32207365}, uint128 = 0x2030302e322073656d6974204077def6}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_Root+31`. It calculates the square root of 15. That is 3.872983, because 3.872983 × 3.872983 is about 15.
- **Registers:**  `rip` was `0x555555555185` and is now `0x55555555518d`. The instruction is 8 bytes long (`f3 0f 51 05 c3 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_Root+31`): `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 12 of 20, line 69: `movss [Root], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x55555555518d <main+77>:    movss  DWORD PTR [rip+0x2ebf],xmm0        # 0x555555558054
(gdb) x/4xb 0x555555558054
0x555555558054:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555195     <main+85>           gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558054
0x555555558054:    0xf6    0xde    0x77    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v8_half = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_float = {0x4077def6, 0x6d697420, 0x32207365, 0x2030302e}, v2_double = {0x6d6974204077def6, 0x2030302e32207365}, v16_int8 = {0xf6, 0xde, 0x77, 0x40, 0x20, 0x74, 0x69, 0x6d, 0x65, 0x73, 0x20, 0x32, 0x2e, 0x30, 0x30, 0x20}, v8_int16 = {0xdef6, 0x4077, 0x7420, 0x6d69, 0x7365, 0x3220, 0x302e, 0x2030}, v4_int32 = {0x4077def6, 0x6d697420, 0x32207365, 0x2030302e}, v2_int64 = {0x6d6974204077def6, 0x2030302e32207365}, uint128 = 0x2030302e322073656d6974204077def6}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558054`. That is the place that we call `Text_Root+35`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Root]`. The number is 3.872983.
- **Registers:**  `rip` was `0x55555555518d` and is now `0x555555555195`. The instruction is 8 bytes long (`f3 0f 11 05 bf 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558054` (`Text_Root+35`) were `00 00 00 00` and are now `f6 de 77 40`. The lowest byte stands first. As a float that is 3.872983.

#### Step 13 of 20, line 70: `cvtss2sd xmm0, [Area]`

*load the product*

```text
(gdb) x/i $rip
=> 0x555555555195 <main+85>:    cvtss2sd xmm0,DWORD PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519d     <main+93>           gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x402e, 0x7365, 0x3220, 0x302e, 0x2030}, v8_half = {0x0, 0x0, 0x0, 0x402e, 0x7365, 0x3220, 0x302e, 0x2030}, v4_float = {0x0, 0x402e0000, 0x32207365, 0x2030302e}, v2_double = {0x402e000000000000, 0x2030302e32207365}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2e, 0x40, 0x65, 0x73, 0x20, 0x32, 0x2e, 0x30, 0x30, 0x20}, v8_int16 = {0x0, 0x0, 0x0, 0x402e, 0x7365, 0x3220, 0x302e, 0x2030}, v4_int32 = {0x0, 0x402e0000, 0x32207365, 0x2030302e}, v2_int64 = {0x402e000000000000, 0x2030302e32207365}, uint128 = 0x2030302e32207365402e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_Root+31`. It makes a double (8 bytes) from the float 15. The result is 15. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555555195` and is now `0x55555555519d`. The instruction is 8 bytes long (`f3 0f 5a 05 b3 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_Root+31`): `00 00 70 41`. The lowest byte stands first. Reading does not change them. As a float that is 15.

#### Step 14 of 20, line 71: `cvtss2sd xmm1, [Root]`

*load the root*

```text
(gdb) x/i $rip
=> 0x55555555519d <main+93>:    cvtss2sd xmm1,DWORD PTR [rip+0x2eaf]        # 0x555555558054
(gdb) x/4xb 0x555555558054
0x555555558054:    0xf6    0xde    0x77    0x40
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a5     <main+101>          gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558054
0x555555558054:    0xf6    0xde    0x77    0x40
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x2073, 0x3531, 0x302e, 0xa30}, v8_half = {0x0, 0xc000, 0xfbde, 0x400e, 0x2073, 0x3531, 0x302e, 0xa30}, v4_float = {0xc0000000, 0x400efbde, 0x35312073, 0xa30302e}, v2_double = {0x400efbdec0000000, 0xa30302e35312073}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0xde, 0xfb, 0xe, 0x40, 0x73, 0x20, 0x31, 0x35, 0x2e, 0x30, 0x30, 0xa}, v8_int16 = {0x0, 0xc000, 0xfbde, 0x400e, 0x2073, 0x3531, 0x302e, 0xa30}, v4_int32 = {0xc0000000, 0x400efbde, 0x35312073, 0xa30302e}, v2_int64 = {0x400efbdec0000000, 0xa30302e35312073}, uint128 = 0xa30302e35312073400efbdec0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558054`. That is the place that we call `Text_Root+35`. It makes a double (8 bytes) from the float 3.872983. The result is 3.872983456. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a5`. The instruction is 8 bytes long (`f3 0f 5a 0d af 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558054` (`Text_Root+35`): `f6 de 77 40`. The lowest byte stands first. Reading does not change them. As a float that is 3.872983.

#### Step 15 of 20, line 72: `lea rdi, [Text_Root]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <main+101>:    lea    rdi,[rip+0x2e85]        # 0x555555558031
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558031     93824992247857         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ac     <main+108>          gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558031` goes into `rdi`. This is the address of `Text_Root`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558031`. `rip` was `0x5555555551a5` and is now `0x5555555551ac`. The instruction is 7 bytes long (`48 8d 3d 85 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 20, line 73: `mov eax, 2`

*2 numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551ac <main+108>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558031     93824992247857         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b1     <main+113>          gs_base 0x0                0
  r8  0x19               25                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held 25 (in hex `0x19`). That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x19` and is now `0x2`. `rip` was `0x5555555551ac` and is now `0x5555555551b1`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 20, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+113>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551b6
(gdb) continue
(gdb) info registers
* rax 0x1c               28                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x4                4                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b6     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x38               56                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v4_float = {0xffffff00, 0xffffffff, 0xff, 0xff000000}, v2_double = {0xffffffffffffff00, 0xff000000000000ff}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v4_int32 = {0xffffff00, 0xffffffff, 0xff, 0xff000000}, v2_int64 = {0xffffffffffffff00, 0xff000000000000ff}, uint128 = 0xff000000000000ffffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v4_float = {0xffffff00, 0xffffffff, 0xff, 0xff000000}, v2_double = {0xffffffffffffff00, 0xff000000000000ff}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0xff00}, v4_int32 = {0xffffff00, 0xffffffff, 0xff, 0xff000000}, v2_int64 = {0xffffffffffffff00, 0xff000000000000ff}, uint128 = 0xff000000000000ffffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x1c`. `rsi` was `0x7fffffffe810` and is now `0x7fffffffe811`. `rdi` was `0x555555558031` and is now `0x7fffffffe7e0`. `r8` was `0x19` and is now `0x38`. `r10` was `0x1010` and is now `0x4`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551b1` and is now `0x5555555551b6`. The instruction is 5 bytes long (`e8 7a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 20, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b8     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x38               56                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x5555555551b6` and is now `0x5555555551b8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 20, line 77: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b8 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551bc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x38               56                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551b8` and is now `0x5555555551bc`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 20, line 78: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551bc <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x38               56                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x0da010d1ae4ce197
(gdb) x/59xb 0x555555558010
0x555555558010:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x555555558018:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x555555558020:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x555555558028:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x555555558030:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x555555558038:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x555555558040:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x555555558048:    0x66    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551bc` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `tenth.asm`: the source code

```nasm
;
; FILE: tenth.asm
;
; DESCRIPTION:
; Adds one tenth ten times.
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
Tenth:
  dd        0.1                                                 ; one tenth, or nearly
One:
  dd        1.0                                                 ; exactly one
Text:
  db        "sum %.9f, equal to 1: %d", 10, 0                   ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop and compares with 1.
;
; @details The sum is not exactly 1.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       ecx, 10                                             ; ten times
.main_Next:
  addss     xmm0, [Tenth]                                       ; add one tenth
  dec       ecx                                                 ; one time less
  jnz       .main_Next                                          ; repeat for all
.main_Compare:
  xor       edx, edx                                            ; expect that they are different
  ucomiss   xmm0, [One]                                         ; compare with 1
  sete      dl                                                  ; 1 if both are equal
  cvtss2sd  xmm0, xmm0                                          ; make it a number with 64 bits
  mov       esi, edx                                            ; the first whole number
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 1                                              ; 1 number with a point follows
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
| 23       | `Tenth:`                                                  | A name for the memory that follows. In the code, `Tenth` is the address of its first byte, and `[Tenth]` is what lies there. |
| 24       | `dd 0.1`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `One:`                                                    | A name for the memory that follows. In the code, `One` is the address of its first byte, and `[One]` is what lies there. |
| 26       | `dd 1.0`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "sum %.9f, equal to 1: %d", 10, 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Adds in a loop and compares with 1. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `xorps xmm0, xmm0`                                        | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 48       | `mov ecx, 10`                                             | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 50       | `addss xmm0, [Tenth]`                                     | It adds the number in memory at the place that is called `Tenth` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 51       | `dec ecx`                                                 | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 53       | `.main_Compare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 54       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 55       | `ucomiss xmm0, [One]`                                     | It compares the float in `xmm0` with the number in memory at the place that is called `One`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 56       | `sete dl`                                                 | It writes 1 into `dl` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 57       | `cvtss2sd xmm0, xmm0`                                     | It makes a double from the float: it takes the number in `xmm0` and puts the result into `xmm0`. No flag changes. |
| 58       | `mov esi, edx`                                            | It copies the number in `edx` into `esi`. `edx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 59       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 61       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 65       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 71       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `tenth` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK059
$ nasm -f elf64 tenth.asm
$ gcc tenth.o -o tenth
$ gdb -q ./tenth
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 59 tenth
```

#### Step 1 of 44, line 46: `sub rsp, 8`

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
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 44, line 47: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x555555555144` and is now `0x555555555147`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 44, line 48: `mov ecx, 10`

*ten times*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xa                10                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0xa`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xa                10                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3dcccccd, 0x0, 0x0, 0x0}, v2_double = {0x3dcccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3dcc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3dcccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3dcccccd, 0x0}, uint128 = 0x3dcccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0 + 0.1 = 0.1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 5 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x9                9                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `rcx` was `0xa` and is now `0x9`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x9                9                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x9                9                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3e4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3e4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3e4ccccd, 0x0}, uint128 = 0x3e4ccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.1 + 0.1 = 0.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 8 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `rcx` was `0x9` and is now `0x8`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x8                8                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e99999a, 0x0, 0x0, 0x0}, v2_double = {0x3e99999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x99, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3e99, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e99999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3e99999a, 0x0}, uint128 = 0x3e99999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.2 + 0.1 = 0.3. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 11 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x7                7                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `rcx` was `0x8` and is now `0x7`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7                7                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7                7                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_double = {0x3ecccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0xcc, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3ecc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ecccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3ecccccd, 0x0}, uint128 = 0x3ecccccd}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.3 + 0.1 = 0.4. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 14 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `rcx` was `0x7` and is now `0x6`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x6                6                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.4 + 0.1 = 0.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 17 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x6` and is now `0x5`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f19999a, 0x0, 0x0, 0x0}, v2_double = {0x3f19999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x19, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x3f19, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f19999a, 0x0, 0x0, 0x0}, v2_int64 = {0x3f19999a, 0x0}, uint128 = 0x3f19999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.5 + 0.1 = 0.6. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 20 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x5` and is now `0x4`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x4                4                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f333334, 0x0, 0x0, 0x0}, v2_double = {0x3f333334, 0x0}, v16_int8 = {0x34, 0x33, 0x33, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x3334, 0x3f33, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f333334, 0x0, 0x0, 0x0}, v2_int64 = {0x3f333334, 0x0}, uint128 = 0x3f333334}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.6 + 0.1 = 0.7. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 23 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f4cccce, 0x0, 0x0, 0x0}, v2_double = {0x3f4cccce, 0x0}, v16_int8 = {0xce, 0xcc, 0x4c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xccce, 0x3f4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f4cccce, 0x0, 0x0, 0x0}, v2_int64 = {0x3f4cccce, 0x0}, uint128 = 0x3f4cccce}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.7 + 0.1 = 0.8000001. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 26 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x3` and is now `0x2`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f666668, 0x0, 0x0, 0x0}, v2_double = {0x3f666668, 0x0}, v16_int8 = {0x68, 0x66, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x6668, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f666668, 0x0, 0x0, 0x0}, v2_int64 = {0x3f666668, 0x0}, uint128 = 0x3f666668}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.8000001 + 0.1 = 0.9000001. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 29 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x2` and is now `0x1`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514c     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555156` and is now `0x55555555514c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 44, line 50: `addss xmm0, [Tenth]`

*add one tenth*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Next>:    addss  xmm0,DWORD PTR [rip+0x2ebc]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Next+8>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800001, 0x0, 0x0, 0x0}, v2_double = {0x3f800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800001, 0x0}, uint128 = 0x3f800001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Tenth`. It calculates with the lowest float of each register: 0.9000001 + 0.1 = 1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 58 05 bc 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Tenth`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a float that is 0.1.

#### Step 32 of 44, line 51: `dec ecx`

*one time less*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Next+8>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Next+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `ecx` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 44, line 52: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Next+10>:    jne    0x55555555514c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555158     <main.main_Compare>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555156` and is now `0x555555555158`. The instruction is 2 bytes long (`75 f4`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 44, line 54: `xor edx, edx`

*expect that they are different*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Compare>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515a     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0xffffeb08` (with a sign that is -5368).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x0`. `rip` was `0x555555555158` and is now `0x55555555515a`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 44, line 55: `ucomiss xmm0, [One]`

*compare with 1*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Compare+2>:    ucomiss xmm0,DWORD PTR [rip+0x2eb3]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x80    0x3f
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800001, 0x0, 0x0, 0x0}, v2_double = {0x3f800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800001, 0x0}, uint128 = 0x3f800001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `One`. It compares two floats: 1 and 1. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x555555555161`. The instruction is 7 bytes long (`0f 2e 05 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `PF` was 1 and is now 0, `ZF` was 1 and is now 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`One`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 36 of 44, line 56: `sete dl`

*1 if both are equal*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Compare+9>:    sete   dl
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555164     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `dl` becomes 0.
- **Registers:**  `rip` was `0x555555555161` and is now `0x555555555164`. The instruction is 3 bytes long (`0f 94 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 44, line 57: `cvtss2sd xmm0, xmm0`

*make it a number with 64 bits*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Compare+12>:    cvtss2sd xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x2000, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x20000000, 0x3ff00000, 0x0, 0x0}, v2_double = {0x3ff0000020000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x20, 0x0, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x2000, 0x0, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x20000000, 0x3ff00000, 0x0, 0x0}, v2_int64 = {0x3ff0000020000000, 0x0}, uint128 = 0x3ff0000020000000}
```

- **What:** It makes a double (8 bytes) from the float 1. The result is 1.000000119. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555168`. The instruction is 4 bytes long (`f3 0f 5a c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 44, line 58: `mov esi, edx`

*the first whole number*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Compare+16>:    mov    esi,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516a     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `esi`. The number is `0`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x555555555168` and is now `0x55555555516a`. The instruction is 2 bytes long (`89 d6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 44, line 59: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Compare+18>:    lea    rdi,[rip+0x2ea7]        # 0x555555558018
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558018` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558018`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 3d a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 44, line 60: `mov eax, 1`

*1 number with a point follows*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Compare+25>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558018     93824992247832         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555176     <main.main_Compare+…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1`. `rip` was `0x555555555171` and is now `0x555555555176`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 44, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Compare+30>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517b
(gdb) continue
(gdb) info registers
* rax 0x1f               31                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x1f               31                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x7573, 0x206d, 0x2e31, 0x3030, 0x3030, 0x3030, 0x3131, 0x2c39}, v8_half = {0x7573, 0x206d, 0x2e31, 0x3030, 0x3030, 0x3030, 0x3131, 0x2c39}, v4_float = {0x206d7573, 0x30302e31, 0x30303030, 0x2c393131}, v2_double = {0x30302e31206d7573, 0x2c39313130303030}, v16_int8 = {0x73, 0x75, 0x6d, 0x20, 0x31, 0x2e, 0x30, 0x30, 0x30, 0x30, 0x30, 0x30, 0x31, 0x31, 0x39, 0x2c}, v8_int16 = {0x7573, 0x206d, 0x2e31, 0x3030, 0x3030, 0x3030, 0x3131, 0x2c39}, v4_int32 = {0x206d7573, 0x30302e31, 0x30303030, 0x2c393131}, v2_int64 = {0x30302e31206d7573, 0x2c39313130303030}, uint128 = 0x2c3931313030303030302e31206d7573}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x202c, 0x7165, 0x6175, 0x206c, 0x6f74, 0x3120, 0x203a, 0xa30}, v8_half = {0x202c, 0x7165, 0x6175, 0x206c, 0x6f74, 0x3120, 0x203a, 0xa30}, v4_float = {0x7165202c, 0x206c6175, 0x31206f74, 0xa30203a}, v2_double = {0x206c61757165202c, 0xa30203a31206f74}, v16_int8 = {0x2c, 0x20, 0x65, 0x71, 0x75, 0x61, 0x6c, 0x20, 0x74, 0x6f, 0x20, 0x31, 0x3a, 0x20, 0x30, 0xa}, v8_int16 = {0x202c, 0x7165, 0x6175, 0x206c, 0x6f74, 0x3120, 0x203a, 0xa30}, v4_int32 = {0x7165202c, 0x206c6175, 0x31206f74, 0xa30203a}, v2_int64 = {0x206c61757165202c, 0xa30203a31206f74}, uint128 = 0xa30203a31206f74206c61757165202c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 31 (in hex `0x1f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1f`. `rsi` was `0x0` and is now `0x7fffffffe810`. `rdi` was `0x555555558018` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x1f`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555176` and is now `0x55555555517b`. The instruction is 5 bytes long (`e8 b5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 44, line 63: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1f               31                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 31 (in hex `0x1f`).
- **Registers:**  `rax` was `0x1f` and is now `0x0`. `rip` was `0x55555555517b` and is now `0x55555555517d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 44, line 64: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555181     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x1f               31                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555517d` and is now `0x555555555181`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 44, line 65: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Pop_Registers+6>:    ret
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
  r8  0x1f               31                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x4b68f131ffb0c9b0
(gdb) x/34xb 0x555555558010
0x555555558010:    0xcd    0xcc    0xcc    0x3d    0x00    0x00    0x80    0x3f
0x555555558018:    0x73    0x75    0x6d    0x20    0x25    0x2e    0x39    0x66
0x555555558020:    0x2c    0x20    0x65    0x71    0x75    0x61    0x6c    0x20
0x555555558028:    0x74    0x6f    0x20    0x31    0x3a    0x20    0x25    0x64
0x555555558030:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555181` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `convert.asm`: the source code

```nasm
;
; FILE: convert.asm
;
; DESCRIPTION:
; From whole numbers to floats and back.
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
Points:
  dd        7                                                   ; a whole number
Half:
  dd        0.5                                                 ; one half
Text:
  db        "cut %d, rounded %d", 10, 0                         ; line for both ways

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Halves 7 and turns the result back in two ways.
;
; @details cvttss2si cuts, cvtss2si rounds.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  cvtsi2ss  xmm0, dword [Points]                                ; 7 becomes 7.0
  mulss     xmm0, [Half]                                        ; 3.5
  cvttss2si esi, xmm0                                           ; cut the part behind the point
  cvtss2si  edx, xmm0                                           ; round to the nearest number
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
| 23       | `Points:`                                                 | A name for the memory that follows. In the code, `Points` is the address of its first byte, and `[Points]` is what lies there. |
| 24       | `dd 7`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Half:`                                                   | A name for the memory that follows. In the code, `Half` is the address of its first byte, and `[Half]` is what lies there. |
| 26       | `dd 0.5`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "cut %d, rounded %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Halves 7 and turns the result back in two ways. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `cvtsi2ss xmm0, dword [Points]`                           | It makes a float from the whole number: it takes the number in memory at the place that is called `Points` and puts the result into `xmm0`. No flag changes. |
| 48       | `mulss xmm0, [Half]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Half`. These are floats. The result stays in `xmm0`. No flag changes. |
| 49       | `cvttss2si esi, xmm0`                                     | It makes a whole number from the float, with everything behind the point cut off: it takes the number in `xmm0` and puts the result into `esi`. No flag changes. |
| 50       | `cvtss2si edx, xmm0`                                      | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `edx`. No flag changes. |
| 51       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 53       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 54       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 55       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 57       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 63       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `convert` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK059
$ nasm -f elf64 convert.asm
$ gcc convert.o -o convert
$ gdb -q ./convert
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 59 convert
```

#### Step 1 of 11, line 46: `sub rsp, 8`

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
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 11, line 47: `cvtsi2ss xmm0, dword [Points]`

*7 becomes 7.0*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    cvtsi2ss xmm0,DWORD PTR [rip+0x2ec4]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40e00000, 0x0, 0x0, 0x0}, v2_double = {0x40e00000, 0x0}, v16_int8 = {0x0, 0x0, 0xe0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40e0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40e00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40e00000, 0x0}, uint128 = 0x40e00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Points`. It makes a float from the whole number 7. The result 7 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555555144` and is now `0x55555555514c`. The instruction is 8 bytes long (`f3 0f 2a 05 c4 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Points`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 3 of 11, line 48: `mulss xmm0, [Half]`

*3.5*

```text
(gdb) x/i $rip
=> 0x55555555514c <main+12>:    mulss  xmm0,DWORD PTR [rip+0x2ec0]        # 0x555555558014
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main+20>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x00    0x00    0x00    0x3f
(gdb) x/28xb 0x555555558010
0x555555558010:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x3f
0x555555558018:    0x63    0x75    0x74    0x20    0x25    0x64    0x2c    0x20
0x555555558020:    0x72    0x6f    0x75    0x6e    0x64    0x65    0x64    0x20
0x555555558028:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40600000, 0x0, 0x0, 0x0}, v2_double = {0x40600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4060, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40600000, 0x0, 0x0, 0x0}, v2_int64 = {0x40600000, 0x0}, uint128 = 0x40600000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558014`. That is the place that we call `Half`. It calculates with the lowest float of each register: 7 × 0.5 = 3.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x55555555514c` and is now `0x555555555154`. The instruction is 8 bytes long (`f3 0f 59 05 c0 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Half`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

**This page shows the steps 1 to 3 of the 11 steps of `convert`.** You find all of them in the extra book [43-floats.pdf](../textbook/steps/43-floats.pdf).

The other steps follow in [Week 60a](../WEEK060/WEEK060a.md).

---

## More Programs

The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) shows the steps of the other programs of this chapter, too: `average` (29), `broken` (10), `fall` (106), `far` (20), `fixed` (11), `order` (11).

[Back to Week 59](WEEK059.md)
